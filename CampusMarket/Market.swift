import SwiftUI
import PhotosUI
import UIKit

struct CampusBid: Codable, Identifiable {
    var id = UUID()
    let amount: Int
    var counter: Int?
    let contact: String
}

struct Listing: Codable, Identifiable {
    var id = UUID()
    var title: String
    var price: Int
    var number: String
    var notes: String
    var wanted: Bool
    var closed = false
    var photo: Data?
    var category: String?
    var pickup: String?
    var artwork: String?
    var bookmarked: Bool?
    var owned: Bool?
    var bidding: Bool?
    var bids: [CampusBid]?
    var condition: String?
    var model: String?
    var included: String?

    var accepted: CampusBid?
    var availability: String?
    var extraPhotos: [Data]?
    var responses: [UUID]?

    var isAuction: Bool { !wanted }
    var displayedPrice: Int { accepted?.amount ?? bids?.last?.amount ?? price }
    var priceLabel: String {
        if accepted != nil { return "Agreed price" }
        if wanted { return "Budget" }
        if isAuction { return bids?.last == nil ? (bidding == true ? "Starting bid" : "Asking price") : "Highest bid" }
        return "Fixed price"
    }
    func accepts(_ bid: CampusBid) -> Bool {
        guard isAuction, !closed, accepted == nil, bid.amount > 0, (bidding != true || bid.amount >= price),
              bid.amount > (bids?.last?.amount ?? 0) else { return false }
        return (10...15).contains(bid.contact.count) && bid.contact.allSatisfy(\.isNumber)
    }
    mutating func record(_ bid: CampusBid) -> Bool {
        guard accepts(bid) else { return false }
        bids = (bids ?? []) + [bid]
        return true
    }
}

@main
struct CampusMarketApp: App {
    var body: some Scene { WindowGroup { Market() } }
}

private let categories = ["Study", "Tech", "Hostel", "Sport", "Music", "Other"]
private let forest = Color(red: 0.043, green: 0.22, blue: 0.16)
private let lime = Color(red: 0.85, green: 0.96, blue: 0.46)
private let paper = Color(red: 0.97, green: 0.97, blue: 0.94)

extension Listing {
    var status: String { closed ? (wanted ? "Found" : "Sold") : (accepted != nil ? "Reserved" : wanted ? "Wanted" : "For sale") }
    var spot: String { pickup?.isEmpty == false ? pickup! : "On campus" }
    var isExample: Bool { Self.examples.contains { $0.id == id } }
    var canEdit: Bool { owned ?? (!isExample && !notes.hasPrefix("Demo listing.")) }
    static let examples: [Listing] = {
        let rows: [(String, Int, String, String, String, Bool, String)] = [
            ("Studio headphones", 1450, "Tech", "Library entrance", "Cushions are in good shape. Comes with the cable. Happy to let you test them at pickup.", false, "headphones"),
            ("Engineering book bundle", 480, "Study", "Academic block", "Three first-year textbooks. A few pencil notes in the margins. Selling as a set.", false, "books"),
            ("Badminton racket", 550, "Sport", "Sports court", "Lightweight racket with a fresh grip. Includes two practice shuttles.", false, "racket"),
            ("Adjustable desk lamp", 380, "Hostel", "Hostel lobby", "Moving rooms this weekend. The neck bends and the switch works smoothly.", false, "lamp"),
            ("Scientific calculator", 650, "Study", "Library entrance", "Looking for a non-programmable calculator for the next semester. Used is fine.", true, "calculator"),
            ("Canvas daypack", 700, "Hostel", "Cafeteria", "Fits my notebooks and a 13-inch laptop. Zips work and the straps are adjustable.", false, "backpack"),
            ("Beginner acoustic guitar", 2400, "Music", "Student centre", "Looking for a full-size acoustic to practise on. Can meet after class.", true, "guitar"),
            ("Folding laptop stand", 420, "Tech", "Academic block", "Metal stand with several height settings. Folds flat into a backpack.", false, "stand"),
            ("Ceramic coffee mug", 80, "Hostel", "Hostel lobby", "Clearing my shelf before moving out. No chips or cracks.", false, "mug"),
            ("Graph paper & drawing sheets", 120, "Study", "Academic block", "Need an unused pad for engineering graphics. A partly used pad is fine if ten sheets remain.", true, "symbol:doc.on.doc"),
            ("USB-C to HDMI adapter", 450, "Tech", "Library entrance", "Looking for an adapter to connect my laptop to the projector for our presentation.", true, "symbol:cable.connector"),
            ("Clip-on reading light", 220, "Hostel", "Hostel lobby", "Need a small light for the top bunk. Rechargeable preferred.", true, "symbol:lightbulb"),
            ("Classical guitar for practice", 1900, "Music", "Student centre", "Nylon strings and soft case included. You can try a few chords at pickup.", false, "guitar"),
            ("Discrete maths revision set", 300, "Study", "Library entrance", "Textbook and two workbooks from last term. Answers are pencilled in on some pages.", false, "books"),
            ("Spare badminton racket", 350, "Sport", "Sports court", "Looking for a spare for doubles on Friday. Any grip colour works.", true, "symbol:figure.badminton"),
            ("Over-ear headphones for editing", 1100, "Tech", "Academic block", "Need wired headphones for editing our short film. Working cable is essential.", true, "symbol:headphones"),
            ("Everyday college backpack", 480, "Hostel", "Student centre", "Recently washed. The front pocket fits a calculator and charger.", false, "backpack"),
            ("Ceramic tea cup", 90, "Hostel", "Cafeteria", "Spare mug from my room. Can hand it over after lunch.", false, "mug"),
            ("USB keyboard", 550, "Tech", "Academic block", "Looking for a full-size keyboard with working arrow keys for the lab.", true, "symbol:keyboard"),
            ("Table tennis paddle", 250, "Sport", "Sports court", "Either hand is fine. Looking for something for casual singles games.", true, "symbol:figure.table.tennis"),
            ("Acoustic guitar capo", 150, "Music", "Student centre", "Need a spring capo for a six-string acoustic before our next rehearsal.", true, "symbol:music.note"),
            ("Scientific calculator with cover", 520, "Study", "Library entrance", "Fresh battery, slide cover included. All keys work.", false, "calculator"),
            ("Portable laptop riser", 290, "Tech", "Hostel lobby", "Lightweight adjustable stand. A few scratches underneath.", false, "stand"),
            ("Desk lamp for studio work", 310, "Hostel", "Academic block", "Selling my spare adjustable lamp. Can bring it to the studio after class.", false, "lamp"),
            ("Chess set for hostel games", 200, "Other", "Hostel lobby", "Found a folding board for our common room. Thanks!", true, "symbol:square.grid.3x3"),
            ("Acoustic guitar with gig bag", 1200, "Music", "Student centre", "Taking bids on my practice guitar until I close the listing. Small scuff on the back. Try it at pickup.", false, "guitar")
        ]
        return rows.enumerated().map { index, row in
            Listing(id: UUID(uuidString: String(format: "00000000-0000-4000-8000-%012d", index+10))!,
                    title: row.0, price: row.1, number: String(format: "00000 %05d", index+10),
                    notes: row.4, wanted: row.5, closed: index == 8 || row.0 == "Chess set for hostel games", category: row.2, pickup: row.3, artwork: row.6, bidding: row.0 == "Acoustic guitar with gig bag", condition: row.5 ? nil : "Used", included: row.0 == "Acoustic guitar with gig bag" ? "Gig bag" : nil)
        }
    }()
}

struct ItemImage: View {
    let item: Listing
    var body: some View {
        GeometryReader { proxy in
            Group {
                if let data = item.photo, let picture = UIImage(data: data) {
                    Image(uiImage: picture).resizable().scaledToFill()
                } else if let art = item.artwork, art.hasPrefix("symbol:") {
                    ZStack {
                        Color(red: 0.90, green: 0.94, blue: 0.82)
                        Image(systemName: String(art.dropFirst(7))).font(.system(size: 38, weight: .light)).foregroundStyle(forest)
                    }
                } else if let art = item.artwork {
                    Image(art).resizable().scaledToFill()
                } else {
                    ZStack { forest.opacity(0.09); Image(systemName: "tag").font(.largeTitle).foregroundStyle(forest) }
                }
            }.frame(width: proxy.size.width, height: proxy.size.height).clipped()
        }
    }
}

struct Market: View {
    @AppStorage("campusListings.v1") private var saved = Data()
    @State private var listings: [Listing] = []
    @State private var search = ""
    @State private var category = "All"
    @State private var purpose = "All"
    @State private var order = "Feed order"
    @State private var budget = 0
    @State private var location = "Any pickup spot"
    @State private var editing: Listing?
    @State private var savedOnly = false
    @State private var posting = false
    var visible: [Listing] {
        let matches = listings.filter { item in
            (!savedOnly || item.bookmarked == true) &&
            (category == "All" || item.category == category) &&
            (purpose == "All" || (purpose == "Bidding" ? item.isAuction && !item.closed && item.accepted == nil : purpose == "Closed" ? item.closed : item.status == purpose)) &&
            (budget == 0 || item.displayedPrice <= budget) &&
            (location == "Any pickup spot" || item.spot == location) &&
            (search.isEmpty || [item.title,item.category ?? "",item.spot].joined(separator: " ").localizedCaseInsensitiveContains(search))
        }
        switch order {
        case "Price: low to high": return matches.sorted { $0.displayedPrice < $1.displayedPrice }
        case "Price: high to low": return matches.sorted { $0.displayedPrice > $1.displayedPrice }
        default: return matches
        }
    }
    func persist() { if let data = try? JSONEncoder().encode(listings) { saved = data } }
    func load() {
        let old = (try? JSONDecoder().decode([Listing].self, from: saved)) ?? []
        listings = old + Listing.examples.filter { example in !old.contains { $0.id == example.id } }
        persist()
    }
    func bookmark(_ id: UUID) {
        guard let i = listings.firstIndex(where: { $0.id == id }) else { return }
        listings[i].bookmarked = listings[i].bookmarked != true
        persist()
    }
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    header
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack {
                            ForEach(["All"] + categories, id: \.self) { name in
                                Button(name) { category = name }
                                    .font(.subheadline.weight(.semibold)).padding(.horizontal, 16).padding(.vertical, 9)
                                    .foregroundStyle(category == name ? .white : forest)
                                    .background(category == name ? forest : .white, in: Capsule())
                            }
                        }.padding(.horizontal, 16)
                    }
                    HStack {
                        Text(savedOnly ? "Saved listings" : "Campus listings").font(.title2.bold())
                        Text("\(visible.count)").font(.caption.monospacedDigit()).foregroundStyle(.secondary)
                        Spacer()
                        Menu {
                            Menu("Listing type") {
                                Picker("Listing type", selection: $purpose) {
                                    ForEach(["All", "For sale", "Wanted", "Bidding", "Closed"], id: \.self) { Text($0) }
                                }.pickerStyle(.inline)
                            }
                            Menu("Sort") {
                                Picker("Sort", selection: $order) {
                                    ForEach(["Feed order", "Price: low to high", "Price: high to low"], id: \.self) { Text($0) }
                                }.pickerStyle(.inline)
                            }
                            Menu("Maximum price or budget") {
                                Picker("Maximum price or budget", selection: $budget) {
                                    Text("Any price").tag(0)
                                    ForEach([250,500,1000,2000], id: \.self) { Text("Up to ₹\($0)").tag($0) }
                                }.pickerStyle(.inline)
                            }
                            Menu("Pickup") {
                                Picker("Pickup", selection: $location) {
                                    ForEach(["Any pickup spot"] + Set(listings.map(\.spot)).sorted(), id: \.self) { Text($0) }
                                }.pickerStyle(.inline)
                            }
                        } label: { Label("Refine", systemImage: "slider.horizontal.3").font(.subheadline.bold()) }

                    }.padding(.horizontal, 16)
                    if purpose != "All" || order != "Feed order" || budget != 0 || location != "Any pickup spot" {
                        HStack {
                            Text([purpose == "All" ? nil : purpose, order == "Feed order" ? nil : order, budget == 0 ? nil : "Up to ₹\(budget)", location == "Any pickup spot" ? nil : location].compactMap { $0 }.joined(separator: " · ")).font(.caption)
                            Spacer()
                            Button("Clear") { resetRefinements() }.font(.caption.bold())
                        }.padding(.horizontal, 16)
                    }
                    if visible.isEmpty {
                        Text(savedOnly ? "Save a listing using its bookmark. Check your filters to see more." : "No listings match your search and filters.").foregroundStyle(.secondary).padding()
                    }
                    LazyVGrid(columns: [GridItem(.adaptive(minimum: 150), spacing: 12)], alignment: .leading, spacing: 14) {
                        ForEach(visible) { item in
                            ZStack(alignment: .topTrailing) {
                                NavigationLink(value: item.id) {
                                    VStack(alignment: .leading, spacing: 0) {
                                        ItemImage(item: item).aspectRatio(1.3, contentMode: .fit)
                                        VStack(alignment: .leading, spacing: 5) {
                                            Text(item.status.uppercased()).font(.caption2.bold()).tracking(1).foregroundStyle(forest)
                                            Text(item.title).font(.subheadline.weight(.semibold)).lineLimit(2, reservesSpace: true)
                                            Text("₹\(item.displayedPrice)").font(.title3.bold())
                                            Label(item.spot, systemImage: "mappin").font(.caption).foregroundStyle(.secondary).lineLimit(1)
                                        }.padding(11)
                                    }.frame(maxWidth: .infinity, alignment: .leading).background(.white, in: RoundedRectangle(cornerRadius: 15)).clipShape(RoundedRectangle(cornerRadius: 15))
                                }.buttonStyle(.plain)
                                Button { bookmark(item.id) } label: {
                                    Image(systemName: item.bookmarked == true ? "bookmark.fill" : "bookmark")
                                        .font(.footnote.bold()).frame(width: 30,height: 30).background(.white, in: Circle()).frame(width: 44,height: 44)
                                }.accessibilityLabel(item.bookmarked == true ? "Unsave \(item.title)" : "Save \(item.title)")
                            }
                        }
                    }.padding(.horizontal, 16)
                }.padding(.bottom)
            }.background(paper)
            .safeAreaInset(edge: .bottom) {
                HStack {
                    shelfButton("Browse", icon: "square.grid.2x2", saved: false)
                    Spacer()
                    Button { posting = true } label: { Label("Post", systemImage: "plus").bold().padding(.horizontal, 22).padding(.vertical, 10).background(forest, in: Capsule()).foregroundStyle(.white) }
                    Spacer()
                    NavigationLink(value: "activity") {
                        VStack { Image(systemName: "tray.full"); Text("My Activity").font(.caption2.bold()) }
                    }
                    Spacer()
                    shelfButton("Saved", icon: "bookmark", saved: true)
                }.padding(.horizontal, 25).padding(.vertical, 8).background(.white)
            }
            .navigationBarTitleDisplayMode(.inline)
            .toolbar(.hidden, for: .navigationBar)
            .navigationDestination(for: String.self) { _ in
                ActivityView(listings: listings).toolbar(.visible, for: .navigationBar)
            }
            .navigationDestination(for: UUID.self) { id in
                if let i = listings.firstIndex(where: { $0.id == id }) {
                    details(listings[i]).toolbar(.visible, for: .navigationBar)
                }
            }
            .onAppear { if listings.isEmpty { load() } }
            .sheet(isPresented: $posting) {
                PostForm(initialWanted: purpose == "Wanted") { item in
                    listings.insert(item, at: 0)
                    persist()
                    resetFilters()
                    savedOnly = false
                }
            }
            .sheet(item: $editing) { original in
                PostForm(item: original) { updated in
                    if let i = listings.firstIndex(where: { $0.id == updated.id }) {
                        listings[i] = updated
                        persist()
                    }
                }
            }
        }.tint(forest).preferredColorScheme(.light)
    }
    func resetRefinements() {
        purpose = "All"
        order = "Feed order"
        budget = 0
        location = "Any pickup spot"
    }
    func resetFilters() {
        category = "All"
        purpose = "All"
        search = ""
        resetRefinements()
    }
    func shelfButton(_ text: String, icon: String, saved: Bool) -> some View {
        Button { savedOnly = saved; resetFilters() } label: {
            VStack(spacing: 3) { Image(systemName: icon); Text(text).font(.caption2.bold()) }
                .foregroundStyle(savedOnly == saved ? forest : .secondary).frame(minWidth: 50, minHeight: 44)
        }
    }
    var header: some View {
        VStack(alignment: .leading, spacing: 13) {
            HStack {
                Text("Hi, Raghav").font(.subheadline.weight(.medium)).foregroundStyle(lime)
                Spacer()
                HStack(spacing: 6) {
                    Image("MarketMark").resizable().scaledToFit()
                        .frame(width: 32, height: 32)
                        .clipShape(RoundedRectangle(cornerRadius: 8))
                        .accessibilityHidden(true)
                    Text("SRM AP").font(.headline.bold()).tracking(2)
                }
            }
            Text("Campus Market").font(.system(size: 36, weight: .bold, design: .serif))
            HStack {
                Image(systemName: "magnifyingglass")
                TextField("Search items or pickup spots", text: $search).submitLabel(.search)
                if !search.isEmpty { Button { search = "" } label: { Image(systemName: "xmark.circle.fill") }.accessibilityLabel("Clear search") }
            }.padding(11).background(.white, in: RoundedRectangle(cornerRadius: 11)).foregroundStyle(forest)
        }.padding(18).foregroundStyle(.white).background(forest)
    }
    func details(_ item: Listing) -> some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                Gallery(item: item).aspectRatio(1.5, contentMode: .fit).clipShape(RoundedRectangle(cornerRadius: 18))
                Text([item.status, item.category].compactMap { $0 }.joined(separator: "   ·   ").uppercased()).font(.caption.bold()).tracking(1).foregroundStyle(forest)
                Text(item.title).font(.largeTitle.bold())
                Text(item.priceLabel).font(.caption.bold()).foregroundStyle(.secondary)
                Text("₹\(item.displayedPrice)").font(.title.bold())
                if item.isAuction {
                    if item.bids?.last != nil { Text("Listed at ₹\(item.price)").font(.subheadline) }
                    BidPanel(item: item) { bid in
                        guard let i = listings.firstIndex(where: { $0.id == item.id }),
                              listings[i].record(bid) else { return false }
                        persist()
                        return true
                    }
                }
                ExchangeTools(item: item, listings: listings) { updated in
                    if let index = listings.firstIndex(where: { $0.id == updated.id }) { listings[index] = updated }
                    else { listings.insert(updated, at: 0) }
                    persist()
                }
                if let time = item.availability, !time.isEmpty { Label(time, systemImage: "clock") }
                Label(item.spot, systemImage: "mappin.and.ellipse").foregroundStyle(.secondary)
                if let model = item.model, !model.isEmpty { LabeledContent("Brand / model", value: model) }
                if let condition = item.condition, !condition.isEmpty { LabeledContent(item.wanted ? "Preferred condition" : "Condition", value: condition) }
                if let included = item.included, !included.isEmpty { LabeledContent(item.wanted ? "Requested extras" : "Included", value: included) }
                if !item.notes.isEmpty {
                    Text(item.wanted ? "What I’m looking for" : "Product description").font(.headline)
                    Text(item.notes)
                }
                Divider()
                Text(item.wanted ? "Buyer’s number" : "Seller’s number").font(.headline)
                Text(item.number).font(.title2.monospacedDigit()).textSelection(.enabled)
                if item.isExample { Text("Sample post · Demo phone number").font(.caption).foregroundStyle(.secondary) }
                if item.canEdit {
                    Button { editing = item } label: { Label("Edit listing", systemImage: "pencil") }
                }
                Button(item.closed ? "Reopen listing" : (item.wanted ? "Mark as found" : "Mark as sold")) {
                    if let i = listings.firstIndex(where: { $0.id == item.id }) { listings[i].closed.toggle(); if !listings[i].closed { listings[i].accepted = nil }; persist() }
                }.buttonStyle(.borderedProminent)
            }.padding().frame(maxWidth: .infinity, alignment: .leading)
        }.background(paper).navigationTitle("Listing details")
        .toolbar { Button { bookmark(item.id) } label: { Label("Toggle saved listing", systemImage: item.bookmarked == true ? "bookmark.fill" : "bookmark") } }
    }
}
struct BidPanel: View {
    let item: Listing
    let submit: (CampusBid) -> Bool
    @State private var amount = ""
    @State private var phone = ""
    @State private var feedback = ""
    var draft: CampusBid { CampusBid(amount: Int(amount) ?? 0, contact: phone) }
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            if !item.closed && item.accepted == nil {
                Text("Place a bid").font(.headline)
                Text(item.bids?.last == nil ? (item.bidding == true ? "Bid at least ₹\(item.price)." : "Make an offer. The seller’s asking price is ₹\(item.price).") : "Enter more than ₹\(item.displayedPrice). The seller closes bidding.").font(.caption)
                TextField("Your bid in ₹", text: $amount).keyboardType(.numberPad)
                TextField("Bidder phone (10–15 digits)", text: $phone).keyboardType(.numberPad)
                Button("Submit bid") {
                    if submit(draft) {
                        amount = ""
                        phone = ""
                        feedback = "Bid recorded"
                    } else { feedback = "Check the current bid and try again." }
                }.disabled(!item.accepts(draft)).buttonStyle(.borderedProminent)
                if !feedback.isEmpty { Text(feedback).font(.caption) }
            }
            if let bids = item.bids, !bids.isEmpty {
                DisclosureGroup("Bid history (\(bids.count))") {
                    ForEach(bids.reversed()) { bid in
                        LabeledContent("₹\(bid.amount)", value: bid.contact).font(.subheadline)
                    }
                }
            }
        }.textFieldStyle(.roundedBorder).padding().background(.white, in: RoundedRectangle(cornerRadius: 14))
    }
}

struct PostForm: View {
    @Environment(\.dismiss) private var dismiss
    @State private var bidding = false
    @State private var condition = ""
    @State private var model = ""
    @State private var included = ""
    var hasBids: Bool { original?.bids?.isEmpty == false }
    @State private var wanted = false
    @State private var title = ""
    @State private var price = ""
    @State private var number = ""
    @State private var category = "Study"
    @State private var pickup = ""
    @State private var notes = ""
    @State private var availability = ""
    @State private var extras: [Data] = []
    @State private var loadingExtras = false
    @State private var picker: PhotosPickerItem?
    @State private var photo: Data?
    @State private var readyPicker: PhotosPickerItem?
    @State private var photoError = false
    let post: (Listing) -> Void
    let original: Listing?
    var saleOnly: Bool
    init(item: Listing? = nil, saleOnly: Bool = false, initialWanted: Bool = false, post: @escaping (Listing) -> Void) {
        self.saleOnly = saleOnly
        original = item
        self.post = post
        _bidding = State(initialValue: item?.bidding ?? false)
        _condition = State(initialValue: item?.condition ?? "")
        _model = State(initialValue: item?.model ?? "")
        _included = State(initialValue: item?.included ?? "")
        _wanted = State(initialValue: item?.wanted ?? initialWanted)
        _title = State(initialValue: item?.title ?? "")
        _price = State(initialValue: item.map { String($0.price) } ?? "")
        _number = State(initialValue: item?.number ?? "")
        _category = State(initialValue: item?.category ?? "Study")
        _pickup = State(initialValue: item?.pickup ?? "")
        _notes = State(initialValue: item?.notes ?? "")
        _availability = State(initialValue: item?.availability ?? "")
        _extras = State(initialValue: item?.extraPhotos ?? [])
        _photo = State(initialValue: item?.photo)
    }
    var valid: Bool {
        let digits = number.filter(\.isNumber)
        return !title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty &&
            (Int(price) ?? -1) >= (bidding && !wanted ? 1 : 0) && (10...15).contains(digits.count) &&
            number.allSatisfy { $0.isNumber || "+ ()-".contains($0) } && picker == readyPicker && !loadingExtras
    }
    var body: some View {
        NavigationStack {
            Form {
                Section("What are you posting?") {
                    Picker("Listing type", selection: $wanted) {
                        Text("For sale").tag(false)
                        Text("Wanted").tag(true)
                    }.pickerStyle(.segmented).disabled(hasBids || saleOnly || original?.responses?.isEmpty == false)
                    TextField(wanted ? "Maximum budget in ₹" : bidding ? "Starting bid in ₹" : "Selling price in ₹", text: $price).keyboardType(.numberPad).disabled(hasBids)
                }
                Section("Product details") {
                    TextField("Item title", text: $title)
                    TextField("Brand or model (optional)", text: $model)
                    Picker(wanted ? "Preferred condition" : "Condition", selection: $condition) {
                        Text("Unspecified").tag("")
                        ForEach(["New", "Like new", "Used", "Needs repair"], id: \.self) { Text($0) }
                    }
                    Picker("Category", selection: $category) { ForEach(categories, id: \.self) { Text($0) } }
                    TextField("Campus pickup spot (optional)", text: $pickup)
                    TextField("Pickup availability (e.g. weekdays after 4 PM)", text: $availability)
                    TextField(wanted ? "What would you like included?" : "What’s included? (optional)", text: $included)
                    TextField(wanted ? "Describe what you’re looking for" : "Product description, features and wear", text: $notes, axis: .vertical).lineLimit(2...6)
                    PhotosPicker(selection: $picker, matching: .images) {
                        Label(photo == nil ? "Add photo (optional)" : "Change photo", systemImage: "photo")
                    }
                    if let photo, let img = UIImage(data: photo) { Image(uiImage: img).resizable().scaledToFit().frame(maxHeight: 150) }
                    if photo != nil { ExtraPhotoEditor(cover: $photo, photos: $extras, loading: $loadingExtras) }
                    if photoError { Text("Couldn’t load the photo. Choose another or post without it.").font(.caption) }
                }
                Section {
                    TextField("Phone number", text: $number).keyboardType(.phonePad)
                } footer: { Text("Your number appears on this listing. Enter 10–15 digits.") }
            }.navigationTitle(original == nil ? "New listing" : "Edit listing")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("Cancel") { dismiss() } }
                ToolbarItem(placement: .confirmationAction) { Button(original == nil ? "Post" : "Save") {
                    guard valid, let amount = Int(price) else { return }
                    post(Listing(id: original?.id ?? UUID(), title: title.trimmingCharacters(in: .whitespacesAndNewlines), price: amount, number: number, notes: notes, wanted: wanted, closed: original?.closed ?? false, photo: photo, category: category, pickup: pickup, bookmarked: original?.bookmarked, owned: true, bidding: !wanted && bidding, bids: original?.bids, condition: condition, model: model, included: included, accepted: original?.accepted, availability: availability, extraPhotos: extras, responses: original?.responses))
                    dismiss()
                }.disabled(!valid) }
            }.task(id: picker) {
                guard let picker else { return }
                let data = try? await picker.loadTransferable(type: Data.self)
                guard !Task.isCancelled else { return }
                photo = data.flatMap { UIImage(data: $0)?.preparingThumbnail(of: CGSize(width: 800, height: 800))?.jpegData(compressionQuality: 0.7) }
                photoError = photo == nil
                readyPicker = picker
            }
        }
    }
}

struct ActivityView: View {
    let listings: [Listing]
    @State private var tab = "My listings"
    var items: [Listing] {
        listings.filter { item in
            switch tab {
            case "Bids received": return item.canEdit && item.bids?.isEmpty == false
            case "Bids placed": return item.bids?.isEmpty == false
            default: return item.canEdit
            }
        }
    }
    var body: some View {
        List {
            Picker("Activity", selection: $tab) {
                ForEach(["My listings", "Bids received", "Bids placed"], id: \.self) { Text($0) }
            }.pickerStyle(.segmented)
            if items.isEmpty { Text("No activity here yet.").foregroundStyle(.secondary) }
            ForEach(items) { item in
                NavigationLink(value: item.id) {
                    VStack(alignment: .leading) {
                        Text(item.title).font(.headline)
                        Text("\(item.status) · ₹\(item.displayedPrice) · \(item.bids?.count ?? 0) bids").font(.caption)
                    }
                }
            }
        }.navigationTitle("My Activity")
    }
}

struct Gallery: View {
    let item: Listing
    var body: some View {
        if let others = item.extraPhotos, !others.isEmpty {
            TabView {
                ItemImage(item: item)
                ForEach(others.indices, id: \.self) { i in
                    if let image = UIImage(data: others[i]) { Image(uiImage: image).resizable().scaledToFit() }
                }
            }.tabViewStyle(.page).indexViewStyle(.page(backgroundDisplayMode: .always))
        } else { ItemImage(item: item) }
    }
}

struct ExtraPhotoEditor: View {
    @Binding var cover: Data?
    @Binding var photos: [Data]
    @Binding var loading: Bool
    @State private var selection: [PhotosPickerItem] = []
    @State private var failed = false
    var body: some View {
        ForEach(photos.indices, id: \.self) { i in
            HStack {
                if let image = UIImage(data: photos[i]) { Image(uiImage: image).resizable().scaledToFit().frame(height: 55) }
                Button("Use as cover") {
                    guard let old = cover else { return }
                    cover = photos[i]
                    photos[i] = old
                }.buttonStyle(.borderless)
                Spacer()
                Button("Remove") { photos.remove(at: i) }.buttonStyle(.borderless)
            }
        }
        if photos.count < 5 {
            PhotosPicker("Add more photos", selection: $selection, maxSelectionCount: 5 - photos.count, matching: .images)
                .disabled(loading)
        }
        if loading { ProgressView() }
        if failed { Text("One or more photos could not be loaded.") }
        Color.clear.frame(height: 0).task(id: selection) {
            guard !selection.isEmpty else { return }
            loading = true
            failed = false
            for pick in selection {
                let data = try? await pick.loadTransferable(type: Data.self)
                guard !Task.isCancelled else { return }
                if let data, let jpeg = UIImage(data: data)?.preparingThumbnail(of: CGSize(width: 800,height: 800))?.jpegData(compressionQuality: 0.7), photos.count < 5 { photos.append(jpeg) }
                else { failed = true }
            }
            loading = false
            selection = []
        }
    }
}

struct ExchangeTools: View {
    let item: Listing
    let listings: [Listing]
    let save: (Listing) -> Void
    @State private var replying = false
    @State private var newOffer = false
    @State private var countering: UUID?
    @State private var price = ""
    @State private var share: SharedCard?
    var candidates: [Listing] {
        listings.filter { $0.canEdit && !$0.wanted && !$0.closed && $0.accepted == nil && !(item.responses ?? []).contains($0.id) }
    }
    func attach(_ offer: Listing) {
        var updated = item
        updated.responses = (item.responses ?? []) + [offer.id]
        save(updated)
    }
    func accept(_ bid: CampusBid, amount: Int) {
        var updated = item
        updated.accepted = CampusBid(id: bid.id, amount: amount, contact: bid.contact)
        save(updated)
    }
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            if let deal = item.accepted {
                Label("Agreed at ₹\(deal.amount) · \(deal.contact)", systemImage: "checkmark.circle")
            } else if !item.closed, let bids = item.bids, !bids.isEmpty {
                DisclosureGroup("Manage offers") {
                    ForEach(bids.reversed()) { bid in
                        VStack(alignment: .leading) {
                            Text("₹\(bid.amount) · \(bid.contact)").font(.headline)
                            HStack {
                                Button("Accept bid") { accept(bid, amount: bid.amount) }
                                Button("Counter") { countering = bid.id; price = "" }
                            }.buttonStyle(.bordered)
                            if countering == bid.id {
                                TextField("Counter price in ₹", text: $price).keyboardType(.numberPad)
                                Button("Send counteroffer") {
                                    guard let value = Int(price), value > bid.amount, let i = item.bids?.firstIndex(where: { $0.id == bid.id }) else { return }
                                    var updated = item
                                    updated.bids?[i].counter = value
                                    save(updated)
                                    countering = nil
                                }.disabled((Int(price) ?? 0) <= bid.amount)
                            }
                            if let counter = bid.counter {
                                Button("Buyer: accept counter of ₹\(counter)") { accept(bid, amount: counter) }
                            }
                        }.frame(maxWidth: .infinity, alignment: .leading).padding(.vertical, 5)
                    }
                }
            }
            if item.wanted {
                if !item.closed {
                    Button("I have this") { replying = true }.buttonStyle(.borderedProminent)
                }
                ForEach(item.responses ?? [], id: \.self) { id in
                    if let offer = listings.first(where: { $0.id == id }) {
                        NavigationLink(value: id) { Label("\(offer.title) · ₹\(offer.price)", systemImage: "arrowshape.turn.up.right") }
                    }
                }
            }
            Button {
                let card = VStack(alignment: .leading, spacing: 12) {
                    Text("SRMAP CAMPUS MARKET").font(.caption.bold())
                    ItemImage(item: item).frame(width: 316,height: 205).clipped()
                    Text(item.title).font(.title.bold())
                    Text("\(item.status) · \(item.priceLabel) ₹\(item.displayedPrice)").bold()
                    Label(item.spot, systemImage: "mappin")
                    if let time = item.availability, !time.isEmpty { Text(time) }
                    Label(item.number, systemImage: "phone")
                }.padding(18).frame(width: 352, alignment: .leading).foregroundStyle(forest).background(paper)
                let renderer = ImageRenderer(content: card)
                renderer.scale = 2
                if let image = renderer.uiImage { share = SharedCard(image: image) }
            } label: { Label("Share listing", systemImage: "square.and.arrow.up") }
        }
        .confirmationDialog("Respond to this request", isPresented: $replying) {
            ForEach(candidates) { offer in Button(offer.title) { attach(offer) } }
            Button("Create a new offer") { newOffer = true }
        }.sheet(isPresented: $newOffer) {
            PostForm(saleOnly: true) { offer in save(offer); attach(offer) }
        }.sheet(item: $share) { SharePanel(image: $0.image) }
    }
}

struct SharedCard: Identifiable {
    let id = UUID()
    let image: UIImage
}
struct SharePanel: UIViewControllerRepresentable {
    let image: UIImage
    func makeUIViewController(context: Context) -> UIActivityViewController {
        UIActivityViewController(activityItems: [image], applicationActivities: nil)
    }
    func updateUIViewController(_ controller: UIActivityViewController, context: Context) {}
}
