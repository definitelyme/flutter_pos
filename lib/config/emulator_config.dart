const String emulatorHost = String.fromEnvironment(
  'EMULATOR_HOST',
  defaultValue: '10.0.2.2',
);

const int authEmulatorPort = 9099;
const int firestoreEmulatorPort = 8080;
const int storageEmulatorPort = 9199;
