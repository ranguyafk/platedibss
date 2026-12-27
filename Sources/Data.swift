import SwiftUI

struct USState: Identifiable { let id, name, url: String }

// id|name|official site. Only Illinois points at a plate tool; the rest are agency home pages.
let states: [USState] = """
AL|Alabama|www.revenue.alabama.gov
AK|Alaska|dmv.alaska.gov
AZ|Arizona|azdot.gov
AR|Arkansas|www.dfa.arkansas.gov
CA|California|www.dmv.ca.gov
CO|Colorado|dmv.colorado.gov
CT|Connecticut|portal.ct.gov/dmv
DE|Delaware|dmv.de.gov
FL|Florida|www.flhsmv.gov
GA|Georgia|dor.georgia.gov
HI|Hawaii|hidot.hawaii.gov
ID|Idaho|itd.idaho.gov
IL|Illinois|apps.ilsos.gov/pickaplate/
IN|Indiana|www.in.gov/bmv
IA|Iowa|iowadot.gov
KS|Kansas|www.ksrevenue.gov
KY|Kentucky|drive.ky.gov
LA|Louisiana|expresslane.org
ME|Maine|www.maine.gov/sos/bmv
MD|Maryland|mva.maryland.gov
MA|Massachusetts|www.mass.gov/rmv
MI|Michigan|www.michigan.gov/sos
MN|Minnesota|dps.mn.gov
MS|Mississippi|www.dor.ms.gov
MO|Missouri|dor.mo.gov
MT|Montana|dojmt.gov
NE|Nebraska|dmv.nebraska.gov
NV|Nevada|dmv.nv.gov
NH|New Hampshire|www.dmv.nh.gov
NJ|New Jersey|www.nj.gov/mvc
NM|New Mexico|www.mvd.newmexico.gov
NY|New York|dmv.ny.gov
NC|North Carolina|www.ncdot.gov/dmv
ND|North Dakota|www.dot.nd.gov
OH|Ohio|bmv.ohio.gov
OK|Oklahoma|oklahoma.gov
OR|Oregon|www.oregon.gov/odot/dmv
PA|Pennsylvania|www.pa.gov
RI|Rhode Island|dmv.ri.gov
SC|South Carolina|scdmvonline.com
SD|South Dakota|dor.sd.gov
TN|Tennessee|www.tn.gov/revenue
TX|Texas|www.txdmv.gov
UT|Utah|dmv.utah.gov
VT|Vermont|dmv.vermont.gov
VA|Virginia|www.dmv.virginia.gov
WA|Washington|dol.wa.gov
WV|West Virginia|transportation.wv.gov
WI|Wisconsin|wisconsindot.gov
WY|Wyoming|www.dot.state.wy.us
""".split(separator: "\n").map { let p = $0.split(separator: "|").map(String.init); return USState(id: p[0], name: p[1], url: "https://" + p[2]) }

struct PlateType: Identifiable, Hashable, Decodable { let name, category, image: String; var id: String { name } }

private func resource(_ name: String) -> String? { Bundle.main.path(forResource: name, ofType: nil, inDirectory: "Plates") }

let catalog: [String: [PlateType]] = resource("plates.json")
    .flatMap { FileManager.default.contents(atPath: $0) }
    .flatMap { try? JSONDecoder().decode([String: [PlateType]].self, from: $0) } ?? [:]

func plateImage(_ state: String, _ name: String) -> UIImage? {
    catalog[state]?.first { $0.name == name }.flatMap { resource($0.image) }.flatMap { UIImage(contentsOfFile: $0) }
}

func plates(_ state: String) -> [(String, [PlateType])] {
    Dictionary(grouping: catalog[state] ?? [], by: \.category).sorted { $0.key < $1.key }.map { ($0.key, $0.value) }
}

enum Kind: String, CaseIterable, Codable { case vanity = "Vanity", personalized = "Personalized" }

// Illinois rules from ilsos.gov brochures VSD 414 (general) and VSD 355 (antique).
func rules(_ state: String, _ plate: String, _ kind: Kind) -> (text: String, pattern: String) {
    guard state == "IL" else { return ("General check only: 2–7 letters or numbers. This state’s own rules are not built in.", "[A-Z0-9]{2,7}") }
    if plate.localizedCaseInsensitiveContains("antique") && !plate.localizedCaseInsensitiveContains("motorcycle") {
        return kind == .vanity ? ("Numbers 1–999, or 1–7 letters.", "[1-9][0-9]{0,2}|[A-Z]{1,7}")
            : ("Numbers first: 1–999 + 1–3 letters, 1–99 + 4, or 1–9 + 5.", "[1-9][0-9]{0,2} [A-Z]{1,3}|[1-9][0-9]? [A-Z]{4}|[1-9] [A-Z]{5}")
    }
    if plate.localizedCaseInsensitiveContains("antique") {
        return kind == .vanity ? ("Numbers 1–999, or 1–5 letters.", "[1-9][0-9]{0,2}|[A-Z]{1,5}")
            : ("Numbers first: 1–99 + 3 letters, or 1–9 + 4.", "[1-9][0-9]? [A-Z]{3}|[1-9] [A-Z]{4}")
    }
    if kind == .vanity { return ("Up to 3 numbers, or 1–7 letters. Never mixed. Some designs allow fewer.", "[0-9]{1,3}|[A-Z]{1,7}") }
    if ["b-truck", "b truck", "recreational"].contains(where: { plate.lowercased().contains($0) }) {
        return ("Numbers first, then a space, then letters.", "[1-9][0-9]? [A-Z]{1,5}|[1-9] [A-Z]{6}")
    }
    return ("1–5 letters + space + 1–99, or 6 letters + space + 1–9. Some designs allow fewer.", "[A-Z]{1,5} [1-9][0-9]?|[A-Z]{6} [1-9]")
}

struct Saved: Codable, Identifiable { var id = UUID(); let state, plate, text: String; let kind: Kind }

final class Store: ObservableObject {
    @Published var items: [Saved] { didSet { UserDefaults.standard.set(try? JSONEncoder().encode(items), forKey: "saved") } }
    init() { items = UserDefaults.standard.data(forKey: "saved").flatMap { try? JSONDecoder().decode([Saved].self, from: $0) } ?? [] }
}
