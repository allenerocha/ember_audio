// Copyright (C) 2026 Morning Light Development LLC
// SPDX-License-Identifier: AGPL-3.0-or-later
// See LICENSE.md and COPYING.iOS for additional Section 7 permissions.

import Foundation
import ClockKit

class ComplicationController: NSObject, CLKComplicationDataSource {

    // MARK: - Complication Configuration

    func getComplicationDescriptors(handler: @escaping ([CLKComplicationDescriptor]) -> Void) {
        let descriptors = [
            CLKComplicationDescriptor(
                identifier: "com.emberaudio.watch.complication",
                displayName: "Ember Audio",
                supportedFamilies: [
                    .modularSmall,
                    .modularLarge,
                    .utilitarianSmall,
                    .utilitarianSmallFlat,
                    .utilitarianLarge,
                    .circularSmall,
                    .extraLarge,
                    .graphicCorner,
                    .graphicCircular,
                    .graphicBezel,
                    .graphicRectangular,
                    .graphicExtraLarge
                ]
            )
        ]
        handler(descriptors)
    }

    func handleSharedComplicationDescriptors(_ complicationDescriptors: [CLKComplicationDescriptor]) {}

    // MARK: - Timeline Configuration

    func getTimelineEndDate(for complication: CLKComplication, withHandler handler: @escaping (Date?) -> Void) {
        handler(nil)
    }

    func getPrivacyBehavior(for complication: CLKComplication, withHandler handler: @escaping (CLKComplicationPrivacyBehavior) -> Void) {
        handler(.showOnLockScreen)
    }

    // MARK: - Timeline Population

    func getCurrentTimelineEntry(for complication: CLKComplication, withHandler handler: @escaping (CLKComplicationTimelineEntry?) -> Void) {
        let info = WatchConnectivityManager.shared.playbackInfo
        if let template = createTemplate(for: complication, info: info) {
            let entry = CLKComplicationTimelineEntry(date: Date(), complicationTemplate: template)
            handler(entry)
        } else {
            handler(nil)
        }
    }

    func getTimelineEntries(for complication: CLKComplication, after date: Date, limit: Int, withHandler handler: @escaping ([CLKComplicationTimelineEntry]?) -> Void) {
        handler(nil)
    }

    // MARK: - Sample Templates

    func getLocalizableSampleTemplate(for complication: CLKComplication, withHandler handler: @escaping (CLKComplicationTemplate?) -> Void) {
        let sample = PlaybackInfo(
            trackId: "sample",
            title: "Sample Track",
            artist: "Ember Artist",
            positionMs: 45000,
            durationMs: 180000,
            isPlaying: true
        )
        handler(createTemplate(for: complication, info: sample))
    }

    // MARK: - Helper to construct templates

    private func createTemplate(for complication: CLKComplication, info: PlaybackInfo) -> CLKComplicationTemplate? {
        let titleText = info.title.isEmpty ? "Ember Audio" : info.title
        let artistText = info.artist.isEmpty ? "Now Playing" : info.artist
        let statusText = info.isPlaying ? "▶ Playing" : "⏸ Paused"

        switch complication.family {
        case .modularLarge:
            return CLKComplicationTemplateModularLargeStandardBody(
                headerTextProvider: CLKSimpleTextProvider(text: titleText),
                body1TextProvider: CLKSimpleTextProvider(text: artistText),
                body2TextProvider: CLKSimpleTextProvider(text: statusText)
            )

        case .modularSmall:
            return CLKComplicationTemplateModularSmallSimpleText(
                textProvider: CLKSimpleTextProvider(text: info.isPlaying ? "▶" : "⏸")
            )

        case .utilitarianLarge:
            return CLKComplicationTemplateUtilitarianLargeFlat(
                textProvider: CLKSimpleTextProvider(text: "\(info.isPlaying ? "▶ " : "⏸ ")\(titleText)")
            )

        case .utilitarianSmall, .utilitarianSmallFlat:
            return CLKComplicationTemplateUtilitarianSmallFlat(
                textProvider: CLKSimpleTextProvider(text: info.isPlaying ? "▶" : "⏸")
            )

        case .circularSmall:
            return CLKComplicationTemplateCircularSmallSimpleText(
                textProvider: CLKSimpleTextProvider(text: info.isPlaying ? "▶" : "⏸")
            )

        case .extraLarge:
            return CLKComplicationTemplateExtraLargeSimpleText(
                textProvider: CLKSimpleTextProvider(text: info.isPlaying ? "▶" : "⏸")
            )

        case .graphicCorner:
            return CLKComplicationTemplateGraphicCornerStackText(
                innerTextProvider: CLKSimpleTextProvider(text: statusText),
                outerTextProvider: CLKSimpleTextProvider(text: titleText)
            )

        case .graphicCircular:
            return CLKComplicationTemplateGraphicCircularStackText(
                line1TextProvider: CLKSimpleTextProvider(text: info.isPlaying ? "▶" : "⏸"),
                line2TextProvider: CLKSimpleTextProvider(text: "EMBER")
            )

        case .graphicBezel:
            let circular = CLKComplicationTemplateGraphicCircularStackText(
                line1TextProvider: CLKSimpleTextProvider(text: info.isPlaying ? "▶" : "⏸"),
                line2TextProvider: CLKSimpleTextProvider(text: "EMBER")
            )
            return CLKComplicationTemplateGraphicBezelCircularText(
                circularTemplate: circular,
                textProvider: CLKSimpleTextProvider(text: "\(titleText) - \(artistText)")
            )

        case .graphicRectangular:
            return CLKComplicationTemplateGraphicRectangularStandardBody(
                headerTextProvider: CLKSimpleTextProvider(text: titleText),
                body1TextProvider: CLKSimpleTextProvider(text: artistText),
                body2TextProvider: CLKSimpleTextProvider(text: statusText)
            )

        case .graphicExtraLarge:
            return CLKComplicationTemplateGraphicExtraLargeCircularStackText(
                line1TextProvider: CLKSimpleTextProvider(text: info.isPlaying ? "▶" : "⏸"),
                line2TextProvider: CLKSimpleTextProvider(text: titleText)
            )

        @unknown default:
            return nil
        }
    }
}
