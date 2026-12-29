// Copyright (C) 2026 Morning Light Development LLC
// SPDX-License-Identifier: AGPL-3.0-or-later
// See LICENSE.md and COPYING.iOS for additional Section 7 permissions.

import 'dart:async';

import 'package:ember_audio/features/subscription/domain/repositories/subscription_repository.dart';
import 'package:ember_audio/features/subscription/presentation/bloc/subscription_event.dart';
import 'package:ember_audio/features/subscription/presentation/bloc/subscription_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:in_app_purchase/in_app_purchase.dart';
import 'package:injectable/injectable.dart';

@injectable
class SubscriptionBloc extends Bloc<SubscriptionEvent, SubscriptionState> {
  SubscriptionBloc(this._subscriptionRepository)
    : super(SubscriptionState(status: _subscriptionRepository.currentStatus)) {
    on<SubscriptionStarted>(_onStarted);
    on<SubscriptionProductsLoadRequested>(_onProductsLoadRequested);
    on<SubscriptionPurchaseRequested>(_onPurchaseRequested);
    on<SubscriptionRestoreRequested>(_onRestoreRequested);
    on<SubscriptionStatusUpdated>(_onStatusUpdated);
    on<SubscriptionClearMessages>(_onClearMessages);
    on<SubscriptionPurchaseErrorOccurred>(_onPurchaseErrorOccurred);
    on<SubscriptionPurchaseCanceledByUser>(_onPurchaseCanceledByUser);
  }

  final SubscriptionRepository _subscriptionRepository;
  StreamSubscription<dynamic>? _statusSub;
  StreamSubscription<dynamic>? _purchaseUpdatesSub;

  Future<void> _onStarted(
    SubscriptionStarted event,
    Emitter<SubscriptionState> emit,
  ) async {
    _statusSub?.cancel();
    _statusSub = _subscriptionRepository.statusStream.listen(
      (status) => add(SubscriptionStatusUpdated(status)),
    );

    _purchaseUpdatesSub?.cancel();
    _purchaseUpdatesSub = _subscriptionRepository.purchaseUpdates.listen((
      purchase,
    ) {
      switch (purchase.status) {
        case PurchaseStatus.error:
          add(
            SubscriptionPurchaseErrorOccurred(
              purchase.error?.message ?? 'Purchase could not be completed.',
            ),
          );
        case PurchaseStatus.canceled:
          add(const SubscriptionPurchaseCanceledByUser());
        case PurchaseStatus.purchased:
        case PurchaseStatus.restored:
        case PurchaseStatus.pending:
          break;
      }
    });

    add(const SubscriptionProductsLoadRequested());
  }

  Future<void> _onProductsLoadRequested(
    SubscriptionProductsLoadRequested event,
    Emitter<SubscriptionState> emit,
  ) async {
    emit(state.copyWith(isLoading: true));
    try {
      final products = await _subscriptionRepository.loadProducts();
      emit(state.copyWith(products: products, isLoading: false));
    } catch (e) {
      emit(
        state.copyWith(
          isLoading: false,
          errorMessage: 'Failed to load subscription options: $e',
        ),
      );
    }
  }

  Future<void> _onPurchaseRequested(
    SubscriptionPurchaseRequested event,
    Emitter<SubscriptionState> emit,
  ) async {
    emit(state.copyWith(isPurchasing: true, clearError: true));
    try {
      final started = await _subscriptionRepository.purchaseSubscription(
        event.product,
      );
      if (!started) {
        emit(
          state.copyWith(
            isPurchasing: false,
            errorMessage: 'Unable to initiate store purchase.',
          ),
        );
      }
      // Note: Completion is handled reactively by statusStream via SubscriptionStatusUpdated
    } catch (e) {
      emit(
        state.copyWith(
          isPurchasing: false,
          errorMessage: 'Purchase failed: $e',
        ),
      );
    }
  }

  Future<void> _onRestoreRequested(
    SubscriptionRestoreRequested event,
    Emitter<SubscriptionState> emit,
  ) async {
    emit(state.copyWith(isLoading: true, clearError: true));
    try {
      await _subscriptionRepository.restorePurchases();
      emit(
        state.copyWith(
          isLoading: false,
          successMessage: 'Purchases restored successfully.',
        ),
      );
    } catch (e) {
      emit(
        state.copyWith(
          isLoading: false,
          errorMessage: 'Failed to restore purchases: $e',
        ),
      );
    }
  }

  Future<void> _onStatusUpdated(
    SubscriptionStatusUpdated event,
    Emitter<SubscriptionState> emit,
  ) async {
    final wasPro = state.isPro;
    final isNowPro = event.status.hasActiveEntitlement;

    if (_subscriptionRepository.currentStatus != event.status) {
      await _subscriptionRepository.updateStatus(event.status);
    }

    emit(
      state.copyWith(
        status: event.status,
        isPurchasing: false,
        successMessage: (!wasPro && isNowPro)
            ? 'Welcome to Ember Pro! 🔥'
            : null,
      ),
    );
  }

  void _onClearMessages(
    SubscriptionClearMessages event,
    Emitter<SubscriptionState> emit,
  ) {
    emit(state.copyWith(clearError: true, clearSuccess: true));
  }

  void _onPurchaseErrorOccurred(
    SubscriptionPurchaseErrorOccurred event,
    Emitter<SubscriptionState> emit,
  ) {
    emit(state.copyWith(isPurchasing: false, errorMessage: event.error));
  }

  void _onPurchaseCanceledByUser(
    SubscriptionPurchaseCanceledByUser event,
    Emitter<SubscriptionState> emit,
  ) {
    emit(state.copyWith(isPurchasing: false));
  }

  @override
  Future<void> close() {
    _statusSub?.cancel();
    _purchaseUpdatesSub?.cancel();
    return super.close();
  }
}
