import SwiftUI
import WidgetKit

/// Legacy COB widget item.
///
/// Active insulin and active carbs now share the combined detailed-view
/// column rendered by `LiveActivityIOBLabelView`; `LiveActivityView`
/// deduplicates the IOB/COB items so this view is not rendered twice.
struct LiveActivityCOBLabelView: View {
    var context: ActivityViewContext<LiveActivityAttributes>
    var additionalState: LiveActivityAttributes.ContentAdditionalState

    var body: some View {
        LiveActivityIOBLabelView(context: context, additionalState: additionalState)
    }
}
