//
//  SymbolPicker.swift
//  Deflector
//
//  Created by Cizzuk on 2026/08/18.
//

import SwiftUI

struct SymbolPicker: View {
    @Environment(\.dismiss) var dismiss

    @State var symbol: String
    var showCustomSymbols: Bool
    var callback: (String) -> Void

    @State private var searchQuery: String = ""

    init(
        _ symbol: String,
        showCustomSymbols: Bool = true,
        callback: @escaping (String) -> Void
    ) {
        self.symbol = symbol
        self.showCustomSymbols = showCustomSymbols
        self.callback = callback
    }

    @ViewBuilder
    private func SymbolButtonsGrid(_ title: LocalizedStringResource, _ names: [String]) -> some View {
        let filteredNames = names.filter { name in
            searchQuery.isEmpty || name.localizedCaseInsensitiveContains(searchQuery)
        }

        if filteredNames.isEmpty {
            EmptyView()
        } else {
            Section(title) {
                LazyVGrid(columns: [GridItem(.adaptive(minimum: 44))], alignment: .center) {
                    ForEach(filteredNames, id: \.self) { name in
                        Button(action: { symbol = name }) {
                            Image(systemName: name)
                                .resizable()
                                .scaledToFit()
                                .frame(width: 28, height: 28)
                                .foregroundStyle(symbol == name ? .accent : .secondary)
                                .padding(8)
                                .accessibilityLabel(name)
                        }
                        .buttonStyle(.plain)
                        .accessibilityAddTraits(symbol == name ? .isSelected : [])
                    }
                }
            }
        }
    }

    private func close() {
        callback(symbol)
        dismiss()
    }

    var body: some View {
        NavigationStack {
            List {
                Section {
                    HStack {
                        Spacer()
                        Group {
                            let symbolImage = SymbolHelper.getSymbolImage(symbol, allowCustom: showCustomSymbols)
                            if symbolImage.type == .custom {
                                symbolImage.image?
                                    .resizable()
                                    .scaledToFit()
                            } else {
                                symbolImage.image?
                                    .font(.system(size: 40, weight: .regular))
                                    .foregroundStyle(Color(uiColor: symbolImage.type == .none ? .placeholderText : .label))
                            }
                        }
                        .frame(width: 50, height: 50)
                        .padding(10)
                        .accessibilityHidden(true)
                        Spacer()
                    }

                    TextField("Symbol Name", text: $symbol)
                        .submitLabel(.done)
                        .onChange(of: symbol) {
                            if symbol.count > 200 {
                                symbol = String(symbol.prefix(200))
                            }
                        }
                } footer: {
                    Text("You can use the symbols included in [SF Symbols](https://developer.apple.com/sf-symbols/).")
                        .padding(.bottom, 10)
                }

                if showCustomSymbols {
                    NavigationLink(destination: CustomSymbols(symbol: $symbol)) {
                        Label("Custom Symbols", systemImage: "photo.badge.plus")
                    }
                    .foregroundStyle(.accent)
                }

                SymbolButtonsGrid(
                    "Maps",
                    [
                        "car.fill", "bus.fill", "bus.doubledecker.fill", "tram.fill", "bicycle", "fuelpump.fill", "binoculars.fill", "map.fill", "figure.walk", "figure.walk.suitcase.rolling", "location.fill", "mappin.and.ellipse", "arrow.up.and.down.and.arrow.left.and.right", "arrow.trianglehead.turn.up.right.diamond.fill", "arrow.turn.up.right", "waveform", "figure.wave", "app.connected.to.app.below.fill", "point.topleft.down.to.point.bottomright.curvepath", "point.bottomleft.forward.to.point.topright.scurvepath",
                    ])

                SymbolButtonsGrid(
                    "Devices",
                    [
                        "car.fill", "car.2.fill", "bolt.car.fill", "applewatch", "macbook", "keyboard.fill", "printer.fill", "server.rack", "tv.fill", "gamecontroller.fill", "headphones", "ear.fill", "hifispeaker.fill", "tv.and.hifispeaker.fill", "earpods", "airpods", "airpods.pro", "appletv.fill", "homepod.fill", "applewatch.radiowaves.left.and.right", "iphone", "iphone.radiowaves.left.and.right", "apps.iphone", "ipad", "ipad.landscape", "ipod", "scanner.fill", "applewatch.side.right", "mediastick", "tv", "vision.pro", "arcade.stick.console.fill", "pc", "macpro.gen3.fill", "macpro.gen2.fill", "macpro.gen1.fill", "homepod.mini.fill", "homepod.2.fill", "flipphone",
                    ])

                SymbolButtonsGrid(
                    "Transportation",
                    [
                        "car.fill", "car.2.fill", "bolt.car.fill", "bus.fill", "bus.doubledecker.fill", "tram.fill", "tram.fill.tunnel", "bicycle", "motorcycle.fill", "airplane", "sailboat.fill", "fuelpump.fill", "airplane.landed", "airplane.cloud", "airplane.ticket.fill", "airplaneseat", "car.ferry.fill", "figure.walk", "figure.walk.suitcase.rolling", "figure.wave", "moped.fill", "scooter", "airplane.departure", "airplane.arrival", "cablecar.fill", "lightrail.fill", "ferry.fill", "truck.box.fill", "ev.charger.fill",
                    ])

                SymbolButtonsGrid(
                    "Automotive",
                    [
                        "car.fill", "car.2.fill", "bolt.car.fill", "fuelpump.fill", "key.fill", "gauge.with.dots.needle.bottom.50percent", "gauge.with.dots.needle.67percent", "exclamationmark.triangle.fill", "fan.fill", "horn.fill", "snowflake", "ev.charger.fill", "road.lanes", "book.and.wrench.fill", "key.radiowaves.forward.fill", "engine.combustion.fill", "oilcan.fill", "suv.side.fill", "car.side.fill", "convertible.side.fill", "horn.blast.fill", "road.lanes.curved.left", "road.lanes.curved.right",
                    ])

                SymbolButtonsGrid(
                    "Health",
                    [
                        "cross.fill", "ear.fill", "heart.fill", "pills.fill", "cross.vial.fill", "bandage.fill", "stethoscope", "syringe.fill", "facemask.fill", "bed.double.fill", "heart.badge.bolt", "brain.filled.head.profile", "brain.fill", "staroflife.fill", "list.bullet.clipboard.fill", "medical.thermometer.fill", "heart.text.clipboard.fill", "ivfluid.bag.fill", "apple.meditate", "sparkle.text.clipboard",
                    ])

                SymbolButtonsGrid(
                    "Objects & Tools",
                    [
                        "sailboat.fill", "building.2.fill", "cart.fill", "takeoutbag.and.cup.and.straw.fill", "bag.fill", "fork.knife", "fuelpump.fill", "umbrella.fill", "signpost.right.and.left.fill", "binoculars.fill", "film.fill", "camera.fill", "document.on.clipboard.fill", "calendar", "paperplane.fill", "briefcase.fill", "folder.fill", "folder.fill.badge.gearshape", "creditcard.fill", "printer.fill", "internaldrive.fill", "externaldrive.connected.to.line.below.fill", "archivebox.fill", "cube.fill", "gamecontroller.fill", "puzzlepiece.fill", "puzzlepiece.extension.fill", "headphones", "speaker.wave.1.fill", "speaker.wave.2.fill", "speaker.wave.3.fill", "speaker.slash.fill", "speaker.fill", "books.vertical.fill", "book.fill", "book.closed.fill", "eyeglasses", "ticket.fill", "theatermasks.fill", "dice.fill", "tennisball.fill", "lifepreserver.fill", "clock.fill", "alarm.fill", "stopwatch.fill", "bell.fill", "trophy.fill", "lightbulb.fill", "flag.fill", "tag.fill", "key.fill", "hourglass", "lock.fill", "lock.open.fill", "battery.100percent", "wand.and.sparkles", "wand.and.rays", "paintbrush.fill", "pencil", "paperclip", "scissors", "magnifyingglass", "link", "eyedropper.halffull", "hammer.fill", "wrench.adjustable.fill", "gear", "screwdriver.fill", "trash.fill", "cup.and.saucer.fill", "carrot.fill", "birthday.cake.fill", "wineglass.fill", "hanger", "washer.fill", "stove.fill", "tshirt.fill", "bathtub.fill", "shower.fill", "pills.fill", "cross.vial.fill", "bandage.fill", "inhaler.fill", "stethoscope", "syringe.fill", "facemask.fill", "graduationcap.fill", "gift.fill", "bed.double.fill", "map.fill", "gauge.with.dots.needle.bottom.50percent", "gauge.with.dots.needle.67percent", "barometer", "pad.header", "text.pad.header", "text.pad.header.badge.plus", "radio.fill", "suitcase.rolling.and.suitcase.fill", "pet.carrier.fill", "theatermask.and.paintbrush", "clock.badge.airplane", "poweroutlet.strip", "dehumidifier.fill", "air.purifier.fill", "heater.vertical.fill", "air.conditioner.vertical.fill", "sprinkler.and.droplets", "spigot.fill", "chair.fill", "robotic.vacuum.fill", "receipt.fill", "pizza.slice.fill", "bookmark.fill", "document.fill", "mappin.and.ellipse", "crop", "camera.filters", "calendar.badge.plus", "calendar.badge.exclamationmark", "timer", "square.and.pencil", "dial.low.fill", "dial.high.fill", "camera.viewfinder", "wallet.pass.fill", "eraser.fill", "pencil.and.scribble", "clipboard.fill", "list.bullet.clipboard.fill", "calendar.badge.clock", "calendar.badge.minus", "calendar.badge.checkmark", "magazine.fill", "photo.artframe", "dumbbell.fill", "duffle.bag.fill", "flag.2.crossed.fill", "flag.pattern.checkered.2.crossed", "flashlight.on.fill", "flashlight.slash", "paintpalette.fill", "gearshape.fill", "gearshape.2.fill", "metronome.fill", "pianokeys.inverse", "paintbrush.pointed.fill", "scroll.fill", "scanner.fill", "handbag.fill", "suitcase.rolling.fill", "lamp.desk.fill", "lamp.ceiling.fill", "fan.floor.fill", "fan.fill", "fan.ceiling.fill", "lamp.floor.fill", "powerplug.fill", "balloon.fill", "fireworks", "party.popper.fill", "popcorn.fill", "frying.pan.fill", "sofa.fill", "watch.analog", "guitars.fill", "stroller.fill", "comb.fill", "horn.fill", "teddybear.fill", "crown.fill", "movieclapper.fill", "film.stack", "compass.drawing", "battery.25percent", "battery.100percent.bolt", "medical.thermometer.fill", "calendar.and.person", "fire.extinguisher.fill", "wallet.bifold.fill", "key.2.on.ring.fill", "helmet.fill", "coat.fill", "jacket.fill", "heart.text.clipboard.fill", "ev.charger.fill", "flag.pattern.checkered", "arcade.stick.console.fill", "personalhotspot", "antenna.radiowaves.left.and.right", "oven.fill", "microwave.fill", "refrigerator.fill", "toilet.fill", "lightbulb.led.fill", "lightbulb.led.wide.fill", "medal.fill", "fossil.shell.fill", "hat.cap.fill", "book.and.wrench.fill", "key.radiowaves.forward.fill", "shippingbox.fill", "bell.badge.fill", "bell.badge.waveform.fill", "bell.slash.fill", "bell.and.waves.left.and.right.fill", "swatchpalette.fill", "mug.fill", "oilcan.fill", "newspaper.fill", "megaphone.fill", "basket.fill", "level.fill", "fireplace.fill", "cabinet.fill", "dryer.fill", "sink.fill", "pin.fill", "shoe.fill", "waterbottle.fill", "sdcard.fill", "simcard.fill", "esim.fill", "scalemass.fill", "hockey.puck.fill", "australian.football.fill", "american.football.fill", "beach.umbrella.fill", "shower.handheld.fill", "signpost.right.fill", "horn.blast.fill", "ivfluid.bag.fill", "hat.widebrim.fill", "globe.desk.fill", "cup.and.heat.waves.fill", "wrench.adjustable.fill", "shield.fill", "chart.xyaxis.line", "sparkle.text.clipboard",
                    ])

                SymbolButtonsGrid(
                    "Gaming",
                    [
                        "house.fill", "gamecontroller.fill", "plus", "circle.circle", "flag.2.crossed.fill", "flag.pattern.checkered.2.crossed", "xmark", "flag.pattern.checkered", "arcade.stick.console.fill", "gearshift.layout.sixspeed", "formfitting.gamecontroller.fill", "dpad.fill",
                    ])

                SymbolButtonsGrid(
                    "Home",
                    [
                        "house.fill", "lightbulb.fill", "washer.fill", "stove.fill", "bathtub.fill", "shower.fill", "bed.double.fill", "stairs", "poweroutlet.strip", "dehumidifier.fill", "air.purifier.fill", "heater.vertical.fill", "air.conditioner.vertical.fill", "sprinkler.and.droplets", "spigot.fill", "sensor.fill", "chair.fill", "robotic.vacuum.fill", "apple.homekit", "lamp.desk.fill", "lamp.ceiling.fill", "fan.floor.fill", "fan.fill", "fan.ceiling.fill", "lamp.floor.fill", "balloon.fill", "party.popper.fill", "popcorn.fill", "frying.pan.fill", "sofa.fill", "house.badge.wifi.fill", "oven.fill", "microwave.fill", "refrigerator.fill", "toilet.fill", "lightbulb.led.fill", "lightbulb.led.wide.fill", "fireplace.fill", "cabinet.fill", "dryer.fill", "sink.fill", "shower.handheld.fill",
                    ])

                SymbolButtonsGrid(
                    "Commerce",
                    [
                        "cart.fill", "bag.fill", "creditcard.fill", "dollarsign", "eurosign", "sterlingsign", "yensign", "bitcoinsign", "signature", "basket.fill", "banknote.fill",
                    ])

                SymbolButtonsGrid(
                    "Objects",
                    [
                        "storefront.fill", "safari.fill", "basketball", "star.fill", "star.leadinghalf.filled", "rectangle.grid.2x2.fill", "rectangle.split.2x1.fill", "rectangle.split.3x1.fill", "square.stack.fill", "paint.bucket.classic",
                    ])

                SymbolButtonsGrid(
                    "Variable",
                    [
                        "thermometer.medium", "chart.bar.fill", "speaker.wave.1.fill", "speaker.wave.2.fill", "speaker.wave.3.fill", "wand.and.rays", "shower.fill", "square.stack.3d.down.forward.fill", "applewatch.radiowaves.left.and.right", "iphone.radiowaves.left.and.right", "sprinkler.and.droplets", "sensor.fill", "ellipsis", "rays", "circle.circle", "dot.radiowaves.right", "dot.radiowaves.up.forward", "wifi", "airplay.audio", "waveform", "livephoto", "slowmo", "timelapse", "apple.homekit", "house.badge.wifi.fill", "humidity.fill", "thermometer.sun.fill", "thermometer.snowflake", "antenna.radiowaves.left.and.right", "key.radiowaves.forward.fill", "bell.badge.waveform.fill", "bell.and.waves.left.and.right.fill", "shower.handheld.fill", "chart.dots.scatter", "chart.bar.xaxis", "chart.bar.yaxis", "chart.bar.xaxis.ascending", "chart.bar.xaxis.descending",
                    ])

                SymbolButtonsGrid(
                    "Weather",
                    [
                        "thermometer.medium", "degreesign.celsius", "degreesign.fahrenheit", "humidity.fill", "sparkles", "moon.haze.fill", "moon.stars.fill", "sun.max.fill", "moon.fill", "snowflake", "cloud.fill", "cloud.rain.fill", "cloud.hail.fill", "cloud.sleet.fill", "cloud.bolt.fill", "cloud.bolt.rain.fill", "cloud.sun.fill", "cloud.sun.rain.fill", "cloud.sun.bolt.fill", "cloud.moon.fill", "cloud.moon.rain.fill", "cloud.moon.bolt.fill", "wind", "wind.snow", "tornado", "thermometer.sun.fill", "thermometer.snowflake", "sunset.fill", "sunrise.fill",
                    ])

                SymbolButtonsGrid(
                    "Nature",
                    [
                        "flame.fill", "mountain.2.fill", "bolt.fill", "drop.fill", "carrot.fill", "fish.fill", "atom", "pawprint.fill", "tortoise.fill", "hare.fill", "dog.fill", "cat.fill", "lizard.fill", "bird.fill", "ant.fill", "ladybug.fill", "leaf.fill", "humidity.fill", "sparkles", "moon.haze.fill", "moon.stars.fill", "sun.max.fill", "moon.fill", "snowflake", "cloud.fill", "cloud.rain.fill", "cloud.hail.fill", "cloud.sleet.fill", "cloud.bolt.fill", "cloud.bolt.rain.fill", "cloud.sun.fill", "cloud.sun.rain.fill", "cloud.sun.bolt.fill", "cloud.moon.fill", "cloud.moon.rain.fill", "cloud.moon.bolt.fill", "wind", "wind.snow", "tornado", "thermometer.sun.fill", "thermometer.snowflake", "sunset.fill", "sunrise.fill", "fossil.shell.fill", "apple.meditate",
                    ])

                SymbolButtonsGrid(
                    "Human",
                    [
                        "shoeprints.fill", "hearingdevice.ear.fill", "figure.stand", "figure.roll", "person.fill", "person.2.fill", "person.3.fill", "figure", "figure.dance", "figure.strengthtraining.traditional", "figure.skiing.crosscountry", "figure.snowboarding", "figure.pool.swim", "figure.hiking", "figure.walk", "figure.run", "brain.filled.head.profile", "brain.fill", "emoji.face.grinning", "hand.raised.fill", "hand.raised.slash.fill", "hand.thumbsup.fill", "figure.walk.suitcase.rolling", "person.number.sign.rectangle", "person.badge.creditcard", "hand.point.up.braille.fill", "face.smiling", "figure.wave", "calendar.and.person", "person.crop.circle.badge.magnifyingglass.fill", "figure.run.treadmill", "figure.walk.treadmill", "figure.ice.skating", "wheelchair", "figure.archery", "figure.basketball", "figure.climbing", "figure.cooldown", "figure.core.training", "figure.curling", "figure.elliptical", "figure.fencing", "figure.gymnastics", "figure.highintensity.intervaltraining", "figure.hockey", "figure.ice.hockey", "figure.indoor.cycle", "figure.outdoor.cycle", "figure.outdoor.rowing", "figure.skateboarding", "figure.stair.stepper", "hand.point.up.left.fill", "hand.tap.fill", "hand.draw.fill", "accessibility.fill", "mustache.fill",
                    ])

                SymbolButtonsGrid(
                    "Keyboard",
                    [
                        "globe", "keyboard.fill", "power", "command", "sun.max.fill",
                    ])

                SymbolButtonsGrid(
                    "Camera & Photos",
                    [
                        "photo.fill", "camera.fill", "bolt.fill", "rectangle.stack.fill", "photo.fill.on.rectangle.fill", "photo.on.rectangle.angled", "camera.aperture", "chevron.backward", "chevron.forward", "chevron.up", "chevron.down", "arrow.down.forward.and.arrow.up.backward", "arrow.trianglehead.2.clockwise.rotate.90", "camera.filters", "livephoto", "livephoto.play", "camera.viewfinder",
                    ])

                SymbolButtonsGrid(
                    "Communication",
                    [
                        "video.fill", "microphone.fill", "message.fill", "text.bubble.fill", "envelope.fill", "envelope.open.fill", "phone.fill", "arrow.up.message.fill", "plus.message.fill", "recordingtape", "quote.bubble.fill", "waveform",
                    ])

                SymbolButtonsGrid(
                    "Media",
                    [
                        "play.rectangle.fill", "play.fill", "backward.fill", "stop.fill", "forward.fill", "infinity", "shuffle", "text.append", "text.insert",
                    ])

                SymbolButtonsGrid(
                    "Connectivity",
                    [
                        "externaldrive.connected.to.line.below.fill", "network", "icloud.fill", "dot.radiowaves.right", "dot.radiowaves.up.forward", "wifi", "personalhotspot", "bolt.horizontal.fill", "bonjour", "antenna.radiowaves.left.and.right",
                    ])

                SymbolButtonsGrid(
                    "Fitness",
                    [
                        "gamecontroller.fill", "tennisball.fill", "trophy.fill", "figure.roll", "figure.dance", "figure.strengthtraining.traditional", "figure.skiing.crosscountry", "figure.snowboarding", "figure.pool.swim", "figure.hiking", "figure.walk", "figure.run", "dumbbell.fill", "sportscourt.fill", "tennis.racket", "skateboard.fill", "duffle.bag.fill", "flag.2.crossed.fill", "flag.pattern.checkered.2.crossed", "figure.run.treadmill", "figure.walk.treadmill", "figure.ice.skating", "flag.pattern.checkered", "figure.archery", "figure.basketball", "figure.climbing", "figure.cooldown", "figure.core.training", "figure.curling", "figure.elliptical", "figure.fencing", "figure.gymnastics", "figure.taichi", "figure.hockey", "figure.ice.hockey", "figure.indoor.cycle", "figure.outdoor.cycle", "figure.outdoor.rowing", "figure.skateboarding", "figure.stair.stepper", "medal.fill", "hockey.puck.fill", "australian.football.fill", "american.football.fill",
                    ])

                SymbolButtonsGrid(
                    "Accessibility",
                    [
                        "hearingdevice.ear.fill", "figure.roll", "figure", "hand.point.up.braille.fill", "arrow.up.and.down.and.arrow.left.and.right", "quote.bubble.fill", "tortoise.fill", "hare.fill", "textformat.size", "wheelchair", "hand.tap.fill", "accessibility.fill", "siri",
                    ])

                SymbolButtonsGrid(
                    "Time",
                    [
                        "clock.fill", "alarm.fill", "stopwatch.fill", "hourglass", "clock.badge.airplane", "timer",
                    ])

                SymbolButtonsGrid(
                    "Privacy & Security",
                    [
                        "key.fill", "lock.fill", "lock.open.fill", "hand.raised.fill", "hand.raised.slash.fill", "exclamationmark.triangle.fill", "checkmark", "nosign", "key.radiowaves.forward.fill", "firewall.fill", "seal.fill", "shield.fill",
                    ])

                SymbolButtonsGrid(
                    "Editing",
                    [
                        "wand.and.sparkles", "wand.and.rays", "paintbrush.fill", "pencil", "scissors", "eyedropper.halffull", "bandage.fill", "crop", "slider.horizontal.3", "camera.filters", "square.and.pencil", "dial.low.fill", "dial.high.fill", "eraser.fill", "scribble.variable", "pencil.and.scribble", "signature", "paintbrush.pointed.fill", "move.3d", "beziercurve",
                    ])

                //                SymbolButtonsGrid("People", [
                //                    ""
                //                ])

                SymbolButtonsGrid(
                    "Symbols",
                    [
                        "square.2.layers.3d.fill", "barcode", "qrcode", "square.and.arrow.down.fill", "square.and.arrow.up", "questionmark", "info", "square.grid.2x2.fill", "square.grid.4x3.fill", "point.3.filled.connected.trianglepath.dotted", "peacesign", "airplay.video", "music.note.list", "music.note", "waveform.path", "plus.square.fill.on.square.fill", "qrcode.viewfinder", "richtext.page.fill", "text.page.fill", "append.page.fill", "apple.terminal.fill", "applescript.fill", "building.classical.columns.fill", "finder", "shazam.logo.fill", "apple.intelligence", "suit.spade.fill", "suit.diamond.fill", "suit.club.fill", "sparkle", "chart.pie", "chart.line.uptrend.xyaxis", "chart.line.downtrend.xyaxis", "pointer.arrow.ipad",
                    ])

                SymbolButtonsGrid(
                    "Arrows",
                    [
                        "arrowshape.turn.up.backward.fill", "arrowshape.turn.up.forward.fill", "chevron.backward", "chevron.forward", "chevron.up", "chevron.down", "arrow.3.trianglepath", "location.fill", "arrow.down.forward.and.arrow.up.backward", "arrow.up.and.down.and.arrow.left.and.right", "arrow.2.squarepath", "arrow.trianglehead.2.clockwise.rotate.90", "shuffle", "arrow.trianglehead.turn.up.right.diamond.fill", "arrow.turn.up.right", "arrow.backward", "arrow.forward", "arrow.up", "arrow.down", "text.append", "arrow.up.forward", "arrow.up.backward", "text.insert",
                    ])

                SymbolButtonsGrid(
                    "Shapes",
                    [
                        "square.fill", "circle.fill", "capsule.portrait.fill", "rectangle.fill", "rectangle.portrait.fill", "oval.fill", "oval.portrait.fill", "triangle.fill", "diamond.fill", "octagon.fill", "hexagon.fill", "pentagon.fill", "seal.fill", "rhombus.fill", "shield.fill",
                    ])

                SymbolButtonsGrid(
                    "Math",
                    [
                        "plus", "radicand.squareroot", "function", "percent", "sum", "compass.drawing", "angle", "graph.2d",
                    ])

                SymbolButtonsGrid(
                    "Indices",
                    [
                        "eurosign", "sterlingsign", "yensign", "bitcoinsign", "p.square.fill", "t.square.fill",
                    ])

                SymbolButtonsGrid(
                    "Text Formatting",
                    [
                        "list.bullet", "checklist", "character.textbox", "signature", "numbers", "textformat.characters", "textformat", "textformat.size", "textformat.superscript", "textformat.subscript", "bold.italic.underline", "characters.lowercase", "characters.uppercase", "text.append", "text.insert", "text.alignleft", "text.aligncenter", "text.alignright", "text.justify", "text.square.filled", "character.text.justify",
                    ])
            }
            .searchable(text: $searchQuery, prompt: "Search by Symbol Name")
            .searchPresentationToolbarBehavior(.avoidHidingContent)
            .navigationTitle("Symbol")
            .navigationBarTitleDisplayMode(.inline)
            .interactiveDismissDisabled()
            .accessibilityAction(.escape) { close() }
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button(role: .confirm, action: { close() })
                        .tint(.dropblue)
                        .buttonStyle(.glassProminent)
                        .keyboardShortcut(.defaultAction)
                }
            }
        }
    }
}
