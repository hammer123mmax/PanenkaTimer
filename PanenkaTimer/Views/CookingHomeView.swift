import SwiftUI
import Combine

struct CookingHomeView: View {
    @EnvironmentObject private var store: CookingTimerStore
    @AppStorage("panenka.preferredWeight") private var weight = 600.0
    @AppStorage("panenka.preferredDoneness") private var donenessValue = Doneness.medium.rawValue
    @AppStorage("panenka.voiceAnnouncements") private var voiceAnnouncements = false
    @ScaledMetric(relativeTo: .largeTitle) private var timerFontSize = 88.0
    @State private var confirmReset = false
    private let ticker = Timer.publish(every: 1, on: .main, in: .common).autoconnect()

    private var selectedDoneness: Doneness { Doneness(rawValue: donenessValue) ?? .medium }

    var body: some View {
        ZStack {
            AppBackdrop()
            if let session = store.session {
                if session.isCompleted {
                    CompletionView(session: session) { store.reset() }
                        .transition(.opacity.combined(with: .scale(scale: 0.97)))
                } else {
                    timerScreen(session)
                        .transition(.opacity)
                }
            } else {
                preparationScreen
                    .transition(.opacity)
            }
        }
        .animation(.easeInOut(duration: 0.25), value: store.session?.isCompleted)
        .animation(.easeInOut(duration: 0.25), value: store.session?.currentStepIndex)
    }

    private var preparationScreen: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 22) {
                HStack {
                    BrandMark()
                    Spacer()
                    Image(systemName: "sun.max.fill")
                        .font(.system(size: 15, weight: .medium))
                        .foregroundStyle(Palette.ember)
                        .frame(width: 42, height: 42)
                        .background(Palette.ember.opacity(0.1), in: Circle())
                        .accessibilityHidden(true)
                }
                .padding(.top, 12)

                VStack(alignment: .leading, spacing: 8) {
                    Eyebrow(text: "Klid. Pánev. Panenka.")
                    Text("Dneska to\nvyjde na první.")
                        .font(.system(size: 34, weight: .bold, design: .rounded))
                        .tracking(-0.9)
                        .lineSpacing(-2)
                        .foregroundStyle(Palette.cream)
                        .fixedSize(horizontal: false, vertical: true)
                    Text("Rituál pro šťavnatou panenku, od Maxe pro Maxe.")
                        .font(.system(size: 15, weight: .regular))
                        .foregroundStyle(Palette.muted)
                }

                weightCard
                donenessPicker
                planCard
                voiceToggle
                safetyNote
                PrimaryActionButton(title: "Připravit pánev", subtitle: "Zobrazit odpočet a začít", systemImage: "arrow.right") {
                    store.start(weightGrams: Int(weight), doneness: selectedDoneness)
                }
                .accessibilityHint("Spustí časovač podle vybrané váhy a propečení")
            }
            .padding(.horizontal, 20)
            .padding(.bottom, 28)
        }
        .scrollIndicators(.hidden)
    }

    private var weightCard: some View {
        SurfaceCard {
            VStack(alignment: .leading, spacing: 12) {
                HStack(alignment: .firstTextBaseline) {
                    VStack(alignment: .leading, spacing: 4) {
                        Eyebrow(text: "Váha masa")
                        Text("Přizpůsobíme tomu každý krok")
                            .font(.system(size: 13, weight: .medium))
                            .foregroundStyle(Palette.muted)
                    }
                    Spacer()
                    HStack(alignment: .firstTextBaseline, spacing: 4) {
                        Text("\(Int(weight))")
                            .font(.system(size: 28, weight: .bold, design: .rounded))
                            .monospacedDigit()
                        Text("g")
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundStyle(Palette.ember)
                    }
                    .foregroundStyle(Palette.cream)
                    .accessibilityElement(children: .combine)
                    .accessibilityLabel("Váha masa, \(Int(weight)) gramů")
                }

                Slider(value: $weight, in: 300...1000, step: 50)
                    .tint(Palette.ember)
                    .accessibilityLabel("Váha panenky")
                    .accessibilityValue("\(Int(weight)) gramů")
                    .accessibilityHint("Zvolte váhu od 300 do 1000 gramů")

                HStack {
                    Text("300 g")
                    Spacer()
                    Text("1 000 g")
                }
                .font(.system(size: 11, weight: .medium))
                .foregroundStyle(Palette.muted)
            }
        }
    }

    private var donenessPicker: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(alignment: .firstTextBaseline) {
                Eyebrow(text: "Propečení")
                Spacer()
                Text("Cíl v jádře: \(selectedDoneness.targetTemperature)")
                    .font(.system(size: 11, weight: .medium))
                    .foregroundStyle(Palette.muted)
            }
            HStack(spacing: 9) {
                ForEach(Doneness.allCases) { doneness in
                    Button {
                        donenessValue = doneness.rawValue
                    } label: {
                        VStack(alignment: .leading, spacing: 7) {
                            Circle()
                                .fill(doneness == .pink ? Palette.ember : doneness == .medium ? Color(hex: 0xD4A06F) : Color(hex: 0x9C7562))
                                .frame(width: 9, height: 9)
                            Text(doneness.title)
                                .font(.system(size: 12, weight: .bold, design: .rounded))
                                .foregroundStyle(Palette.cream)
                                .lineLimit(1)
                                .minimumScaleFactor(0.83)
                            Text(doneness.subtitle)
                                .font(.system(size: 10, weight: .medium))
                                .foregroundStyle(Palette.muted)
                        }
                        .frame(maxWidth: .infinity, minHeight: 68, alignment: .leading)
                        .padding(.horizontal, 11)
                        .background(donenessValue == doneness.rawValue ? Palette.ember.opacity(0.11) : Palette.surface, in: RoundedRectangle(cornerRadius: 17, style: .continuous))
                        .overlay(RoundedRectangle(cornerRadius: 17, style: .continuous).stroke(donenessValue == doneness.rawValue ? Palette.ember.opacity(0.72) : Palette.line, lineWidth: 1))
                    }
                    .buttonStyle(WarmButtonStyle())
                    .accessibilityAddTraits(donenessValue == doneness.rawValue ? .isSelected : [])
                    .accessibilityLabel("\(doneness.title), \(doneness.subtitle), cíl \(doneness.targetTemperature)")
                }
            }
        }
    }

    private var planCard: some View {
        SurfaceCard {
            VStack(alignment: .leading, spacing: 15) {
                HStack(alignment: .center) {
                    VStack(alignment: .leading, spacing: 4) {
                        Eyebrow(text: "Váš plán")
                        Text("Pět jednoduchých kroků")
                            .font(.system(size: 18, weight: .bold, design: .rounded))
                            .foregroundStyle(Palette.cream)
                    }
                    Spacer()
                    Image(systemName: "list.number")
                        .foregroundStyle(Palette.ember)
                }

                ForEach(Array(CookingPlan.steps(weightGrams: Int(weight), doneness: selectedDoneness).enumerated()), id: \.element.id) { index, step in
                    HStack(spacing: 12) {
                        Text(String(format: "%02d", index + 1))
                            .font(.system(size: 11, weight: .bold, design: .rounded))
                            .foregroundStyle(Palette.ember)
                            .frame(width: 32, height: 32)
                            .background(Palette.ember.opacity(0.11), in: Circle())
                        VStack(alignment: .leading, spacing: 2) {
                            Text(step.title)
                                .font(.system(size: 14, weight: .semibold))
                                .foregroundStyle(Palette.cream)
                            Text(step.instruction)
                                .font(.system(size: 11, weight: .regular))
                                .foregroundStyle(Palette.muted)
                                .lineLimit(2)
                        }
                        Spacer(minLength: 5)
                        Text(step.durationSeconds.minutesString)
                            .font(.system(size: 12, weight: .bold, design: .rounded))
                            .monospacedDigit()
                            .foregroundStyle(Palette.cream)
                    }
                    if index < 4 { Rectangle().fill(Palette.line).frame(height: 1).padding(.leading, 44) }
                }
                Text("Časy jsou orientační; nejjistější je teploměr na maso.")
                    .font(.system(size: 11, weight: .medium))
                    .foregroundStyle(Palette.muted)
                    .padding(.top, 2)
                Text("Po posledním otočení zkontroluj teplotu v jádře. Pokud je pod cílem, pokračuj na mírném ohni po minutách tlačítkem +1 min.")
                    .font(.system(size: 11, weight: .medium))
                    .foregroundStyle(Palette.sage)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
    }

    private var voiceToggle: some View {
        Toggle(isOn: $voiceAnnouncements) {
            HStack(spacing: 11) {
                Image(systemName: "waveform")
                    .foregroundStyle(Palette.ember)
                    .frame(width: 34, height: 34)
                    .background(Palette.ember.opacity(0.1), in: Circle())
                VStack(alignment: .leading, spacing: 2) {
                    Text("Řekni mi, co dál")
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundStyle(Palette.cream)
                    Text("České hlasové hlášení při změně kroku")
                        .font(.system(size: 11, weight: .regular))
                        .foregroundStyle(Palette.muted)
                }
            }
        }
        .tint(Palette.ember)
        .padding(.horizontal, 2)
        .accessibilityHint("Hlasové hlášení zazní, když je aplikace otevřená")
    }

    private var safetyNote: some View {
        HStack(alignment: .top, spacing: 10) {
            Image(systemName: "thermometer.medium")
                .font(.system(size: 16, weight: .semibold))
                .foregroundStyle(Palette.sage)
                .padding(.top, 1)
            Text("U celého kusu ověř teplotu v nejtlustším místě. USDA doporučuje nejméně 63 °C a 3 minuty odpočinku; tady máš nastavených 8 minut. Doporučení se podle země liší — podrobnosti najdeš v Tipech.")
                .font(.system(size: 11, weight: .regular))
                .foregroundStyle(Palette.muted)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(.horizontal, 3)
    }

    private func timerScreen(_ session: CookingSession) -> some View {
        ScrollView {
            VStack(spacing: 19) {
                HStack {
                    BrandMark(compact: true)
                    Spacer()
                    Text("\(session.weightGrams) g  ·  \(session.doneness.title)")
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundStyle(Palette.muted)
                }
                .padding(.top, 12)

                VStack(spacing: 5) {
                    Eyebrow(text: "KROK \(min(session.currentStepIndex + 1, session.steps.count)) Z \(session.steps.count)")
                    Text(store.currentStep?.title ?? "Příprava")
                        .font(.system(size: 27, weight: .bold, design: .rounded))
                        .tracking(-0.4)
                        .foregroundStyle(Palette.cream)
                        .multilineTextAlignment(.center)
                    Text(store.currentStep?.instruction ?? "")
                        .font(.system(size: 14, weight: .regular))
                        .foregroundStyle(Palette.muted)
                        .multilineTextAlignment(.center)
                        .fixedSize(horizontal: false, vertical: true)
                        .padding(.horizontal, 18)
                }
                .padding(.top, 10)

                timerDial(session: session)
                    .frame(height: 232)
                    .accessibilityElement(children: .ignore)
                    .accessibilityLabel("Zbývá \(store.remainingSeconds.clockString)")
                    .accessibilityValue("\(store.currentStep?.title ?? "Časovač")")

                if let next = store.nextStep {
                    HStack(spacing: 12) {
                        Image(systemName: "arrow.turn.down.right")
                            .font(.system(size: 13, weight: .bold))
                            .foregroundStyle(Palette.ember)
                        VStack(alignment: .leading, spacing: 3) {
                            Text("PŘIPRAV SE")
                                .font(.system(size: 9, weight: .bold, design: .rounded))
                                .tracking(1.5)
                                .foregroundStyle(Palette.muted)
                            Text(next.title)
                                .font(.system(size: 14, weight: .semibold))
                                .foregroundStyle(Palette.cream)
                        }
                        Spacer()
                        Text(next.durationSeconds.minutesString)
                            .font(.system(size: 12, weight: .bold, design: .rounded))
                            .foregroundStyle(Palette.muted)
                    }
                    .padding(.horizontal, 16)
                    .padding(.vertical, 12)
                    .background(Palette.surface.opacity(0.84), in: RoundedRectangle(cornerRadius: 17, style: .continuous))
                }

                HStack(spacing: 10) {
                    IconActionButton(title: "−1 krok", systemImage: "backward.end.fill", tint: Palette.muted) {
                        store.goBackOneStep()
                    }
                    Button {
                        session.isRunning ? store.pause() : store.resume()
                    } label: {
                        VStack(spacing: 7) {
                            Image(systemName: session.isRunning ? "pause.fill" : "play.fill")
                                .font(.system(size: 17, weight: .bold))
                                .frame(width: 62, height: 54)
                                .foregroundStyle(Color(hex: 0x25140D))
                                .background(LinearGradient(colors: [Palette.ember, Color(hex: 0xFF6D3C)], startPoint: .topLeading, endPoint: .bottomTrailing), in: RoundedRectangle(cornerRadius: 17, style: .continuous))
                            Text(session.isRunning ? "Pauza" : "Pokračovat")
                                .font(.system(size: 11, weight: .bold))
                                .foregroundStyle(Palette.cream)
                        }
                        .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(WarmButtonStyle())
                    .accessibilityLabel(session.isRunning ? "Pozastavit časovač" : "Pokračovat v časovači")
                    IconActionButton(title: "+1 minuta", systemImage: "plus", tint: Palette.cream) {
                        store.addMinute()
                    }
                }

                HStack(spacing: 14) {
                    Button {
                        store.skipCurrentStep()
                    } label: {
                        Label("Přeskočit krok", systemImage: "forward.end.fill")
                            .font(.system(size: 13, weight: .semibold))
                            .foregroundStyle(Palette.cream)
                            .frame(maxWidth: .infinity, minHeight: 48)
                            .background(Palette.surfaceRaised, in: RoundedRectangle(cornerRadius: 15, style: .continuous))
                    }
                    .buttonStyle(WarmButtonStyle())

                    Button(role: .destructive) { confirmReset = true } label: {
                        Label("Reset", systemImage: "arrow.counterclockwise")
                            .font(.system(size: 13, weight: .semibold))
                            .foregroundStyle(Palette.muted)
                            .frame(minWidth: 92, minHeight: 48)
                    }
                    .buttonStyle(WarmButtonStyle())
                }
                .confirmationDialog("Resetovat vaření?", isPresented: $confirmReset, titleVisibility: .visible) {
                    Button("Resetovat časovač", role: .destructive) { store.reset() }
                    Button("Pokračovat ve vaření", role: .cancel) { }
                } message: {
                    Text("Aktuální vaření se ukončí a nezapíše do historie.")
                }
            }
            .padding(.horizontal, 20)
            .padding(.bottom, 28)
        }
        .scrollIndicators(.hidden)
        .onReceive(ticker) { _ in store.refresh() }
    }

    private func timerDial(session: CookingSession) -> some View {
        ZStack {
            Circle()
                .stroke(.white.opacity(0.055), lineWidth: 13)
            Circle()
                .trim(from: 0, to: session.stepProgress(at: store.now))
                .stroke(AngularGradient(colors: [Palette.ember, Palette.vermilion, Palette.ember], center: .center), style: StrokeStyle(lineWidth: 13, lineCap: .round))
                .rotationEffect(.degrees(-90))
                .shadow(color: Palette.ember.opacity(0.25), radius: 10)
                .animation(.easeInOut(duration: 0.35), value: session.currentStepIndex)
            Circle()
                .fill(RadialGradient(colors: [Palette.surfaceRaised, Palette.ink], center: .center, startRadius: 5, endRadius: 145))
                .padding(14)
            VStack(spacing: 4) {
                Text(session.isRunning ? "ZBÝVÁ" : "PAUZA")
                    .font(.system(size: 10, weight: .bold, design: .rounded))
                    .tracking(2.2)
                    .foregroundStyle(Palette.muted)
                Text(store.remainingSeconds.clockString)
                    .font(.system(size: timerFontSize, weight: .bold, design: .rounded))
                    .monospacedDigit()
                    .minimumScaleFactor(0.75)
                    .lineLimit(1)
                    .foregroundStyle(Palette.cream)
                    .contentTransition(.numericText())
                Text("\(session.currentStep?.durationSeconds.minutesString ?? "")")
                    .font(.system(size: 12, weight: .medium))
                    .foregroundStyle(Palette.muted)
            }
        }
        .padding(12)
        .frame(maxWidth: 232)
        .frame(maxWidth: .infinity)
    }
}

private struct CompletionView: View {
    let session: CookingSession
    let startAgain: () -> Void

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 22) {
                BrandMark().padding(.top, 12)

                SurfaceCard(cornerRadius: 30) {
                    VStack(alignment: .leading, spacing: 17) {
                        ZStack {
                            Circle().fill(Palette.ember.opacity(0.12)).frame(width: 74, height: 74)
                            Image(systemName: "checkmark")
                                .font(.system(size: 28, weight: .bold))
                                .foregroundStyle(Palette.ember)
                        }
                        Eyebrow(text: "Rituál dokončen")
                        Text("Tohle bylo\nono, Maxi.")
                            .font(.system(size: 36, weight: .bold, design: .rounded))
                            .tracking(-0.8)
                            .foregroundStyle(Palette.cream)
                            .fixedSize(horizontal: false, vertical: true)
                        Text("Panenka si odpočinula. Teď už jen nakrájet přes vlákno a servírovat.")
                            .font(.system(size: 15))
                            .foregroundStyle(Palette.muted)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                }

                HStack(spacing: 10) {
                    summaryTile(title: "VÁHA", value: "\(session.weightGrams) g", icon: "scalemass")
                    summaryTile(title: "PROPEČENÍ", value: session.doneness.title, icon: "thermometer.medium")
                }
                HStack(spacing: 10) {
                    summaryTile(title: "PLÁN", value: session.plannedSeconds.minutesString, icon: "clock")
                    summaryTile(title: "KROKY", value: "Všech 5", icon: "checkmark.seal")
                }

                PrimaryActionButton(title: "Nové vaření", subtitle: "Připravit další panenku", systemImage: "arrow.right") {
                    startAgain()
                }
            }
            .padding(.horizontal, 20)
            .padding(.bottom, 30)
        }
        .scrollIndicators(.hidden)
    }

    private func summaryTile(title: String, value: String, icon: String) -> some View {
        SurfaceCard(cornerRadius: 20) {
            VStack(alignment: .leading, spacing: 11) {
                Image(systemName: icon)
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundStyle(Palette.ember)
                Text(title)
                    .font(.system(size: 9, weight: .bold, design: .rounded))
                    .tracking(1.1)
                    .foregroundStyle(Palette.muted)
                Text(value)
                    .font(.system(size: 16, weight: .bold, design: .rounded))
                    .foregroundStyle(Palette.cream)
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)
            }
            .padding(15)
        }
    }
}
