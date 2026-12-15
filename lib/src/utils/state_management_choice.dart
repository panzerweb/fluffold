class StateManagement {
  final String name;
  final String packageName;

  const StateManagement({required this.name, required this.packageName});
}

final List<StateManagement> stateManagements = [
  StateManagement(name: "Bloc", packageName: "flutter_bloc"),
  StateManagement(name: "Riverpod", packageName: "flutter_riverpod"),
  StateManagement(name: "Provider", packageName: "provider"),
];

class StateManagementChoice {
  String? chooseStateManagement(String name) {
    final normalized = name.trim().toLowerCase();

    for (final state in stateManagements) {
      if (state.name.toLowerCase() == normalized) {
        return state.packageName;
      }
    }

    return null; // Not found
  }
}
