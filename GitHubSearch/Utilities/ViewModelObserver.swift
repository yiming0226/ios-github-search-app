import Observation

@MainActor
enum ViewModelObserver {
    static func observe<O: Observable>(
        _ viewModel: O,
        access: @escaping (O) -> Void,
        onChange: @escaping () -> Void
    ) {
        withObservationTracking {
            access(viewModel)
        } onChange: {
            Task { @MainActor in
                onChange()
                observe(viewModel, access: access, onChange: onChange)
            }
        }
    }
}
