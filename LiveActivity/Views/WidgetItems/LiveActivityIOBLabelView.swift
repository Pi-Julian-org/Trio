import Foundation
import SwiftUI
import WidgetKit

/// Detailed iOS Live Activity column with active insulin above active carbs.
///
/// The two values intentionally share one widget column. Availability is
/// represented by `nil` in the content state, so an actual zero remains
/// distinguishable from a missing determination/IOB value.
struct LiveActivityIOBLabelView: View {
    var context: ActivityViewContext<LiveActivityAttributes>
    var additionalState: LiveActivityAttributes.ContentAdditionalState

    var body: some View {
        VStack(alignment: .center, spacing: 2) {
            valueText(
                Self.insulinText(additionalState.iob),
                color: Color("Insulin")
            )
            valueText(
                Self.carbsText(additionalState.cob),
                color: .orange
            )
        }
        .multilineTextAlignment(.center)
        // Reserve enough width for the longer insulin line. Without this,
        // SwiftUI shrinks only that line to fit the column, so the two
        // values end up with visibly different font sizes.
        .frame(minWidth: 88)
        .fixedSize(horizontal: true, vertical: false)
        .layoutPriority(1)
    }

    private func valueText(_ text: String, color: Color) -> some View {
        Text(text)
            .font(.title3)
            .fontWeight(.bold)
            .foregroundStyle(context.isStale ? .secondary : color)
            .strikethrough(context.isStale, pattern: .solid, color: .red.opacity(0.6))
            .lineLimit(1)
    }

    static func insulinText(_ value: Decimal?) -> String {
        guard let value else { return "– IE" }
        return "\(formatted(value, maximumFractionDigits: 2)) IE"
    }

    static func carbsText(_ value: Decimal?) -> String {
        guard let value else { return "– gKH" }
        return "\(formatted(value, maximumFractionDigits: 0)) gKH"
    }

    private static func formatted(_ value: Decimal, maximumFractionDigits: Int) -> String {
        let rounded = NSDecimalNumber(decimal: value)
            .rounding(accordingToBehavior: NSDecimalNumberHandler(
                roundingMode: .plain,
                scale: Int16(maximumFractionDigits),
                raiseOnExactness: false,
                raiseOnOverflow: false,
                raiseOnUnderflow: false,
                raiseOnDivideByZero: false
            ))
        // Avoid a signed zero for tiny negative values that round to zero.
        let normalized = rounded == 0 ? NSDecimalNumber.zero : rounded

        let formatter = NumberFormatter()
        formatter.locale = Locale(identifier: "de_DE")
        formatter.numberStyle = .decimal
        formatter.minimumFractionDigits = 0
        formatter.maximumFractionDigits = maximumFractionDigits
        formatter.roundingMode = .halfUp
        return formatter.string(from: normalized) ?? "–"
    }
}
