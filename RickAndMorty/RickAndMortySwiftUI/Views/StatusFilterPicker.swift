import SwiftUI

public struct StatusFilterPicker: View {
    @Binding var selectedStatus: StatusFilter

    public init(selectedStatus: Binding<StatusFilter>) {
        self._selectedStatus = selectedStatus
    }

    public var body: some View {
        Picker("Status", selection: $selectedStatus) {
            ForEach(StatusFilter.allCases) { filter in
                Text(filter.displayName).tag(filter)
            }
        }
        .pickerStyle(SegmentedPickerStyle())
        .padding(.horizontal)
    }
}

struct StatusFilterPicker_Previews: PreviewProvider {
    static var previews: some View {
        StatusFilterPicker(selectedStatus: .constant(.all))
            .previewLayout(.sizeThatFits)
    }
}
