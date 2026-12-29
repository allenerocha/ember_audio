// Copyright (C) 2026 Morning Light Development LLC
// SPDX-License-Identifier: AGPL-3.0-or-later
// See LICENSE.md and COPYING.iOS for additional Section 7 permissions.

final RegExp _alphaNumRegExp = RegExp(r'[\p{L}\p{N}]', unicode: true);

/// Shared sort / index key for media titles and names.
///
/// Strips leading punctuation and English articles (`The` / `A` / `An`) so
/// library lists and the alphabet scrollbar stay aligned (e.g. "The Beatles"
/// sorts and indexes under **B**).

String mediaSortKey(String text) {
  var trimmed = text.trim();
  if (trimmed.isEmpty) return '';

  // Bracketed placeholders keep their own identity for sorting.
  if (trimmed.startsWith('[')) return trimmed;

  // Strip leading non-alphanumeric symbols (quotes, brackets, parens, etc.).
  final alphaNumMatch = _alphaNumRegExp.firstMatch(trimmed);
  if (alphaNumMatch != null && alphaNumMatch.start > 0) {
    trimmed = trimmed.substring(alphaNumMatch.start).trimLeft();
  }

  final lower = trimmed.toLowerCase();
  if (lower.startsWith('the ')) {
    return trimmed.substring(4).trimLeft();
  }
  if (lower.startsWith('an ')) {
    return trimmed.substring(3).trimLeft();
  }
  if (lower.startsWith('a ')) {
    return trimmed.substring(2).trimLeft();
  }
  return trimmed;
}
