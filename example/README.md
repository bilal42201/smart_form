# Smart Form Toolkit example

Run the demo with Flutter 3.44 or newer and Dart 3.12 or newer. From the repository root, run

```sh
cd example
flutter pub get
flutter run
```

The example uses the local package through a path dependency. Both tabs validate on the device and display feedback. The submit callbacks do not store data or send it to a server.

## Compare the two approaches

- **Standard API** builds the username, password and gender fields in Dart. Use **Submit Form** to try the validation rules with sample data.
- **Dynamic JSON** builds fields from a list of maps. Choose **Load Schema 1** for a full name and email address, or **Load Schema 2** for a password, account type, experience and notification preferences.

## Check a schema change

1. Load Schema 1, enter a sample name and leave the email blank. Press **Submit Dynamic Form** to see the required-field feedback.
2. Load Schema 2. The name and email fields disappear. Reload the same schema to start again with fresh field state.
3. Press **Clear Form** to return to the schema picker.

To customize the demo, edit the schema lists in [lib/main.dart](lib/main.dart). Use a distinct `name` for each field in a schema. The controller uses it as the key for both the field value and its validation error.
