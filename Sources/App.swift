import SwiftUI

let gold = Color(red: 0.83, green: 0.66, blue: 0.26)

@main struct PlateDibsApp: App {
    @StateObject private var store = Store()
    @AppStorage("welcomed") private var welcomed = false
    @AppStorage("state") private var state = ""
    @AppStorage("theme") private var theme = "dark"
    var body: some Scene {
        WindowGroup {
            Group {
                if !welcomed { Welcome { welcomed = true } }
                else if state.isEmpty { NavigationStack { StatePicker() } }
                else { Tabs() }
            }
            .environmentObject(store).tint(gold)
            .preferredColorScheme(theme == "system" ? nil : theme == "dark" ? .dark : .light)
        }
    }
}

struct PlateArt: View {
    let text, top: String
    var image: UIImage? = nil
    var bg: [Double] = [255, 255, 255]
    var body: some View {
        if let image {
            // Cover the sample lettering and write the person's text on the design itself.
            Image(uiImage: image).resizable().scaledToFit().overlay {
                GeometryReader { g in
                    if !text.isEmpty {
                        let dark = 0.3 * bg[0] + 0.59 * bg[1] + 0.11 * bg[2] < 128
                        Text(text).font(.system(size: g.size.height * 0.42, weight: .heavy).width(.condensed))
                            .minimumScaleFactor(0.4).lineLimit(1)
                            .foregroundStyle(dark ? Color.white : Color.black)
                            .frame(width: g.size.width * 0.76, height: g.size.height * 0.49)
                            .background(Color(red: bg[0] / 255, green: bg[1] / 255, blue: bg[2] / 255), in: .rect(cornerRadius: 8))
                            .position(x: g.size.width / 2, y: g.size.height * 0.515)
                    }
                }
            }
        } else { blank }
    }
    private var blank: some View {
        VStack(spacing: 2) {
            Text(top).font(.system(.subheadline, design: .serif).weight(.semibold))
            Text(text.isEmpty ? "YOURS" : text).font(.system(size: 46, weight: .heavy, design: .rounded))
                .minimumScaleFactor(0.5).lineLimit(1)
        }
        .foregroundStyle(Color(white: 0.15)).frame(maxWidth: .infinity).padding()
        .background(Color(white: 0.96), in: .rect(cornerRadius: 14))
        .overlay(RoundedRectangle(cornerRadius: 14).stroke(gold, lineWidth: 5))
    }
}

struct AdBanner: View { // Replace with a GADBannerView wrapper when AdMob is added.
    var body: some View { Text("Ad space").font(.caption).foregroundStyle(.secondary).frame(maxWidth: .infinity, minHeight: 50).background(.quaternary) }
}

struct Welcome: View {
    let done: () -> Void
    var body: some View {
        VStack(spacing: 24) {
            Spacer()
            PlateArt(text: "DIBS", top: "PlateDibs")
            Text("Call dibs on your plate").font(.title.bold())
            Text("Pick a plate, check your idea against the rules, then confirm availability on your state’s website.")
                .multilineTextAlignment(.center).foregroundStyle(.secondary)
            Spacer()
            Button(action: done) { Text("Continue").bold().foregroundStyle(.black).frame(maxWidth: .infinity) }
                .buttonStyle(.borderedProminent).controlSize(.large)
        }.padding(24)
    }
}

struct StatePicker: View {
    @AppStorage("state") private var state = ""
    @Environment(\.dismiss) private var dismiss
    @State private var search = ""
    var body: some View {
        List(states.filter { search.isEmpty || $0.name.localizedCaseInsensitiveContains(search) }) { s in
            Button(s.name) { state = s.id; dismiss() }.foregroundStyle(.primary)
        }
        .searchable(text: $search).navigationTitle("Which state are you in?")
    }
}

struct Tabs: View {
    var body: some View {
        TabView {
            tab(PlateList(), "Check", "magnifyingglass")
            tab(SavedList(), "Saved", "bookmark")
            tab(SettingsView(), "Settings", "gearshape")
        }
    }
    func tab(_ view: some View, _ title: String, _ icon: String) -> some View {
        NavigationStack { view.safeAreaInset(edge: .bottom) { AdBanner() } }.tabItem { Label(title, systemImage: icon) }
    }
}

struct PlateCard: View {
    let state: String
    let plate: PlateType
    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            // Artwork bundled in the Plates folder.
            if let image = plateImage(state, plate.name) {
                Image(uiImage: image).resizable().scaledToFit().frame(height: 90).frame(maxWidth: .infinity)
            } else {
                PlateArt(text: "ABC 1", top: states.first { $0.id == state }?.name ?? state)
                    .scaleEffect(0.8).frame(height: 90).opacity(0.5)
            }
            Text(plate.name).font(.subheadline.bold()).lineLimit(1)
            Text(plate.category).font(.caption).foregroundStyle(.secondary)
        }
        .padding(10).background(Color(.secondarySystemGroupedBackground), in: .rect(cornerRadius: 14))
        .accessibilityElement(children: .combine)
    }
}

struct PlateList: View {
    @AppStorage("state") private var state = "IL"
    @State private var search = ""
    @State private var filter = "All"
    var body: some View {
        let groups = plates(state)
        let shown = groups.flatMap { $0.1 }.filter {
            (filter == "All" || $0.category == filter) && (search.isEmpty || $0.name.localizedCaseInsensitiveContains(search))
        }
        ScrollView {
            VStack(alignment: .leading, spacing: 14) {
                Text("Choose a design, then try your idea on it.").foregroundStyle(.secondary)
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack {
                        ForEach(["All"] + groups.map { $0.0 }, id: \.self) { name in
                            Button(name) { filter = name }
                                .buttonStyle(.bordered).buttonBorderShape(.capsule)
                                .tint(filter == name ? gold : .gray)
                        }
                    }
                }
                LazyVGrid(columns: [GridItem(.adaptive(minimum: 160))], spacing: 12) {
                    ForEach(shown) { p in
                        NavigationLink { Checker(state: state, plate: p.name) } label: { PlateCard(state: state, plate: p) }
                            .buttonStyle(.plain)
                    }
                }
                if shown.isEmpty { ContentUnavailableView.search(text: search) }
                GroupBox("Tips for a plate that gets approved") {
                    Text("Keep it short. Avoid anything that could read as offensive. Say it out loud and read it backwards. Save a few backups in case your first choice is taken.")
                        .font(.footnote).frame(maxWidth: .infinity, alignment: .leading)
                }
            }.padding()
        }
        .background(Color(.systemGroupedBackground))
        .searchable(text: $search, prompt: "Search plate designs")
        .onChange(of: state) { filter = "All" }
        .navigationTitle(states.first { $0.id == state }?.name ?? "Plates")
        .toolbar { NavigationLink("Change state") { StatePicker() } }
    }
}

struct Checker: View {
    let state, plate: String
    @State var text = ""
    @State var kind = Kind.vanity
    @State private var result = ""
    @State private var checking = false
    @EnvironmentObject var store: Store
    @Environment(\.openURL) private var openURL
    var body: some View {
        let rule = rules(state, plate, kind)
        let clean = text.trimmingCharacters(in: .whitespaces)
        // Spaces between letters are optional in vanity plates, so ignore them there.
        let test = state == "IL" && kind == .personalized ? clean : clean.replacingOccurrences(of: " ", with: "")
        let valid = test.range(of: "^(\(rule.pattern))$", options: .regularExpression) != nil
        let saved = store.items.contains { $0.state == state && $0.plate == plate && $0.text == clean && $0.kind == kind }
        Form {
            PlateArt(text: clean, top: states.first { $0.id == state }?.name ?? state,
                     image: plateImage(state, plate), bg: catalog[state]?.first { $0.name == plate }?.bg ?? [255, 255, 255]).listRowInsets(EdgeInsets())
            if state == "IL" { Picker("Type", selection: $kind) { ForEach(Kind.allCases, id: \.self) { Text($0.rawValue) } }.pickerStyle(.segmented) }
            Section {
                TextField("Your plate", text: $text).textInputAutocapitalization(.characters).autocorrectionDisabled()
                    .onChange(of: text) { _, new in text = String(new.uppercased().filter { "ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789 ".contains($0) }.prefix(8)) }
                if !clean.isEmpty { Label(valid ? "Fits the format" : "Doesn’t fit the rules", systemImage: valid ? "checkmark.circle.fill" : "xmark.circle.fill").foregroundStyle(valid ? .green : .red) }
            } footer: { Text(rule.text + " The state can refuse offensive combinations.") }
            if state == "FL" {
                Section {
                    Button(checking ? "Checking…" : "Check availability now") {
                        let asked = clean
                        checking = true
                        result = ""
                        Task {
                            do {
                                let free = try await checkFlorida(asked)
                                result = "\(asked): " + (free ? "Available. Final approval is up to the state." : "Not available.")
                            } catch { result = "Couldn’t check right now. Use the state website below." }
                            checking = false
                        }
                    }.disabled(!valid || checking || clean.count > 7)
                    if !result.isEmpty { Text(result) }
                }
            }
            Section {
                Button(checkPages[state] == nil ? "Open state website (no online checker found)" : "Check availability on state website") {
                    UIPasteboard.general.string = clean
                    if let url = states.first(where: { $0.id == state }).flatMap({ URL(string: checkPages[state] ?? $0.url) }) { openURL(url) }
                }.disabled(!valid)
                Button(saved ? "Saved" : "Save plate") { store.items.insert(Saved(state: state, plate: plate, text: clean, kind: kind), at: 0) }.disabled(!valid || saved)
            } footer: { Text("Your plate is copied so you can paste it on the state site.") }
        }.navigationTitle(plate)
    }
}

struct SavedList: View {
    @EnvironmentObject var store: Store
    var body: some View {
        List {
            ForEach(store.items) { i in
                NavigationLink { Checker(state: i.state, plate: i.plate, text: i.text, kind: i.kind) } label: {
                    VStack(alignment: .leading) { Text(i.text).font(.title3.bold()); Text("\(i.state), \(i.plate), \(i.kind.rawValue)").font(.caption).foregroundStyle(.secondary) }
                }
            }.onDelete { store.items.remove(atOffsets: $0) }
        }
        .overlay { if store.items.isEmpty { ContentUnavailableView("No saved plates", systemImage: "bookmark", description: Text("Save a plate from Check to find it here.")) } }
        .navigationTitle("Saved")
    }
}
