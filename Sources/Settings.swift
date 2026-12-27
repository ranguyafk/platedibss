import SwiftUI

let email = "duckhtml@gmail.com"

struct SettingsView: View {
    @AppStorage("theme") private var theme = "dark"
    var body: some View {
        List {
            Picker("Theme", selection: $theme) { Text("Dark").tag("dark"); Text("Light").tag("light"); Text("System").tag("system") }
            NavigationLink("Your state") { StatePicker() }
            NavigationLink("Terms of service") { Page(title: "Terms of service", text: terms) }
            NavigationLink("Privacy policy") { Page(title: "Privacy policy", text: privacy) }
            Section("Contact") { Link(email, destination: URL(string: "mailto:\(email)")!) }
        }.navigationTitle("Settings")
    }
}

struct Page: View {
    let title, text: String
    var body: some View { ScrollView { Text(text).padding() }.navigationTitle(title) }
}

let terms = """
Effective December 26, 2026

1. Acceptance. By using PlateDibs you agree to these terms. If you do not agree, do not use the app.

2. What the app does. PlateDibs helps you draft custom license plate ideas and links you to government websites. For Florida it can query the state’s public inquiry page, but results may be wrong or unavailable. It does not reserve, sell or issue plates.

3. No government affiliation. PlateDibs is independent and is not affiliated with or endorsed by any state or agency.

4. Accuracy. Rules, plate types, fees and links can change or be incomplete. A plate that passes the app’s check may still be unavailable or refused. Confirm everything with your state before paying.

5. Acceptable use. Do not use the app unlawfully, interfere with it, or attempt to misuse linked government services.

6. Third parties. External websites and advertisers have their own terms and policies.

7. Warranty. The app is provided “as is,” without warranties of any kind, to the fullest extent the law allows.

8. Liability. To the fullest extent the law allows, the developer is not liable for indirect, incidental or consequential damages, or for plate fees or rejected applications.

9. Changes. These terms may be updated. Continued use after an update means you accept it.

10. Contact: \(email)
"""

let privacy = """
Effective December 26, 2026

Information we collect. This version of PlateDibs has no accounts, analytics or advertising SDK, and sends no data to the developer. When you check a Florida plate in the app, your plate text is sent to the Florida Department of Highway Safety and Motor Vehicles, which also receives your IP address.

Stored on your device. Your state, theme and saved plates are kept locally. Delete saved plates by swiping, or delete the app to remove everything. Device backups may include this data.

Clipboard. When you tap to check availability, your plate text is copied to your clipboard.

External websites. State websites you open collect information under their own policies.

Email. If you contact us, we receive your address and message and use them to reply.

Advertising. Ad areas are currently empty placeholders. This policy will be updated before ads are added.

Children. The app is not directed to children under 13.

Changes and contact. Updates will appear here. Questions or deletion requests: \(email)
"""
