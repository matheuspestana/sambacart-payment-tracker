//
//  Date+Formatting.swift
//  SambaCartTracker
//

import Foundation

/// Brazilian Portuguese date formatting with cached formatters for performance.
extension Date {

    // MARK: - Cached Formatters

    private static let brLocale = Locale(identifier: "pt_BR")

    private static let shortDateFormatter: DateFormatter = {
        let f = DateFormatter()
        f.locale = brLocale
        f.dateFormat = "dd/MM/yyyy"
        return f
    }()

    private static let timeFormatter: DateFormatter = {
        let f = DateFormatter()
        f.locale = brLocale
        f.dateFormat = "HH:mm"
        return f
    }()

    private static let mediumDateFormatter: DateFormatter = {
        let f = DateFormatter()
        f.locale = brLocale
        f.dateStyle = .medium
        f.timeStyle = .short
        return f
    }()

    private static let relativeFormatter: RelativeDateTimeFormatter = {
        let f = RelativeDateTimeFormatter()
        f.locale = brLocale
        f.unitsStyle = .full
        return f
    }()

    // MARK: - Formatted Strings

    /// "25 de fev. de 2026, 14:30"
    var formattedMediumDate: String {
        Self.mediumDateFormatter.string(from: self)
    }

    /// "25/02/2026"
    var formattedShortDate: String {
        Self.shortDateFormatter.string(from: self)
    }

    /// "14:30"
    var formattedTime: String {
        Self.timeFormatter.string(from: self)
    }

    /// "25/02/2026 às 14:30"
    var formattedDateTime: String {
        "\(formattedShortDate) às \(formattedTime)"
    }

    /// "há 5 minutos", "ontem", "há 3 dias"
    var relativeFormatted: String {
        Self.relativeFormatter.localizedString(for: self, relativeTo: Date())
    }
}
