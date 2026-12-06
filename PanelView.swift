import SwiftUI
import UIKit

struct SliderRow: View {
    let title: String
    @Binding var value: Double

    var body: some View {
        VStack(spacing: 6) {
            HStack {
                Text(title)
                    .font(.system(size: 14, weight: .bold, design: .rounded))
                    .foregroundStyle(Color.iceBlue)
                Spacer()
                Text("\(Int(value))")
                    .font(.system(size: 22, weight: .black, design: .rounded))
                    .foregroundStyle(Color.iceBlue)
            }
            HStack(spacing: 10) {
                stepButton("−", -1)
                Slider(value: $value, in: 0...100, step: 1)
                    .tint(Color.skyMetal)
                stepButton("+", 1)
            }
        }
    }

    private func stepButton(_ label: String, _ d: Double) -> some View {
        Button {
            value = min(100, max(0, value + d))
        } label: {
            Text(label)
                .font(.system(size: 20, weight: .black, design: .rounded))
                .foregroundStyle(Color.iceBlue)
                .frame(width: 38, height: 38)
                .background(Circle().fill(Chrome.button))
                .overlay(Circle().stroke(Color.iceBlue.opacity(0.6), lineWidth: 1))
        }
    }
}

struct SegRow: View {
    let title: String
    let options: [String]
    @Binding var selection: String

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(title)
                .font(.system(size: 14, weight: .bold, design: .rounded))
                .foregroundStyle(Color.iceBlue)
            HStack(spacing: 6) {
                ForEach(options, id: \.self) { o in
                    Button {
                        selection = o
                    } label: {
                        Text(o)
                            .font(.system(size: 13, weight: .heavy, design: .rounded))
                            .foregroundStyle(selection == o ? Color.navy : Color.iceBlue)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 10)
                            .background(RoundedRectangle(cornerRadius: 12).fill(selection == o ? Chrome.active : Chrome.dark))
                            .overlay(RoundedRectangle(cornerRadius: 12).stroke(Color.iceBlue.opacity(0.35), lineWidth: 1))
                    }
                }
            }
        }
    }
}

struct PanelView: View {
    @StateObject private var store = PanelStore()
    @State private var showImport = false
    @State private var confirmDelete = false
    @State private var importText = ""
    @State private var importFailed = false

    var body: some View {
        ZStack {
            Chrome.panel.ignoresSafeArea()
            ScrollView(showsIndicators: false) {
                VStack(spacing: 16) {
                    header
                    profilesCard
                    sensitivityCard
                    controlsCard
                    notesCard
                    actionsCard
                    Text("Made by SG")
                        .font(.system(size: 20, weight: .black, design: .rounded))
                        .italic()
                        .tracking(3)
                        .foregroundStyle(Chrome.text)
                        .shadow(color: Color.black.opacity(0.7), radius: 2, y: 2)
                        .padding(.vertical, 8)
                }
                .padding(.horizontal, 18)
                .padding(.bottom, 24)
            }
            .scrollDismissesKeyboard(.interactively)
        }
        .sheet(isPresented: $showImport) { importSheet }
        .confirmationDialog("¿Eliminar este perfil?", isPresented: $confirmDelete, titleVisibility: .visible) {
            Button("Eliminar", role: .destructive) { store.deleteCurrent() }
            Button("Cancelar", role: .cancel) {}
        }
    }

    private var header: some View {
        VStack(spacing: 2) {
            Text("PANEL GAMER")
                .font(.system(size: 34, weight: .black, design: .rounded))
                .tracking(5)
                .foregroundStyle(Chrome.text)
                .shadow(color: Color.black.opacity(0.6), radius: 3, y: 2)
            Text("SENSIBILIDAD Y CONFIGURACIÓN")
                .font(.system(size: 11, weight: .bold, design: .rounded))
                .tracking(3)
                .foregroundStyle(Color.iceBlue.opacity(0.85))
        }
        .padding(.top, 10)
    }

    private func field(_ placeholder: String, _ text: Binding<String>) -> some View {
        TextField(placeholder, text: text)
            .font(.system(size: 15, weight: .semibold, design: .rounded))
            .foregroundStyle(Color.iceBlue)
            .autocorrectionDisabled()
            .padding(12)
            .background(RoundedRectangle(cornerRadius: 14).fill(Chrome.dark))
            .overlay(RoundedRectangle(cornerRadius: 14).stroke(Color.iceBlue.opacity(0.35), lineWidth: 1))
    }

    private var profilesCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            SectionTitle(text: "PERFILES")
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    ForEach(store.profiles) { p in
                        Button {
                            store.currentID = p.id
                        } label: {
                            Text(p.name.isEmpty ? "Perfil" : p.name)
                                .font(.system(size: 13, weight: .heavy, design: .rounded))
                                .foregroundStyle(p.id == store.currentID ? Color.navy : Color.iceBlue)
                                .padding(.horizontal, 16).padding(.vertical, 10)
                                .background(Capsule().fill(p.id == store.currentID ? Chrome.active : Chrome.button))
                                .overlay(Capsule().stroke(Color.iceBlue.opacity(0.6), lineWidth: 1))
                        }
                    }
                    Button {
                        store.add()
                    } label: {
                        Text("+ NUEVO")
                            .font(.system(size: 13, weight: .heavy, design: .rounded))
                            .foregroundStyle(Color.iceBlue)
                            .padding(.horizontal, 16).padding(.vertical, 10)
                            .background(Capsule().fill(Chrome.dark))
                            .overlay(Capsule().stroke(Color.iceBlue.opacity(0.6), lineWidth: 1))
                    }
                }
            }
            field("Juego (ej. Free Fire)", store.binding(\.game))
            field("Nombre del perfil", store.binding(\.name))
        }
        .panelCard()
    }

    private var sensitivityCard: some View {
        VStack(alignment: .leading, spacing: 14) {
            SectionTitle(text: "SENSIBILIDAD")
            SliderRow(title: "General", value: store.binding(\.general))
            SliderRow(title: "Mira roja", value: store.binding(\.red))
            SliderRow(title: "Mira 2x", value: store.binding(\.x2))
            SliderRow(title: "Mira 4x", value: store.binding(\.x4))
            SliderRow(title: "Francotirador", value: store.binding(\.sniper))
            SliderRow(title: "Giroscopio", value: store.binding(\.gyro))
        }
        .panelCard()
    }

    private var controlsCard: some View {
        VStack(alignment: .leading, spacing: 14) {
            SectionTitle(text: "PANTALLA Y CONTROLES")
            SliderRow(title: "Tamaño del botón de disparo", value: store.binding(\.btnSize))
            SliderRow(title: "Opacidad de los botones", value: store.binding(\.btnOpacity))
            SegRow(title: "Dedos", options: ["2", "3", "4", "5"], selection: store.binding(\.fingers))
            SegRow(title: "FPS", options: ["30", "60", "90", "120"], selection: store.binding(\.fps))
            SegRow(title: "Gráficos", options: ["Suave", "Medio", "Alto", "Ultra"], selection: store.binding(\.gfx))
            Toggle(isOn: store.binding(\.gyroOn)) {
                Text("Giroscopio activado")
                    .font(.system(size: 14, weight: .bold, design: .rounded))
                    .foregroundStyle(Color.iceBlue)
            }
            .tint(Color.skyMetal)
        }
        .panelCard()
    }

    private var notesCard: some View {
        VStack(alignment: .leading, spacing: 10) {
            SectionTitle(text: "NOTAS")
            TextEditor(text: store.binding(\.notes))
                .scrollContentBackground(.hidden)
                .foregroundStyle(Color.iceBlue)
                .frame(minHeight: 90)
                .padding(8)
                .background(RoundedRectangle(cornerRadius: 14).fill(Chrome.dark))
                .overlay(RoundedRectangle(cornerRadius: 14).stroke(Color.iceBlue.opacity(0.35), lineWidth: 1))
        }
        .panelCard()
    }

    private var actionsCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            SectionTitle(text: "ACCIONES")
            LazyVGrid(columns: [GridItem(.flexible(), spacing: 10), GridItem(.flexible())], spacing: 10) {
                Button("DUPLICAR") { store.duplicate() }
                    .buttonStyle(MetalButtonStyle())
                Button("ELIMINAR") { confirmDelete = true }
                    .buttonStyle(MetalButtonStyle())
                ShareLink(item: store.summary()) { Text("COMPARTIR RESUMEN") }
                    .buttonStyle(MetalButtonStyle())
                ShareLink(item: store.exportJSON()) { Text("EXPORTAR TODO") }
                    .buttonStyle(MetalButtonStyle())
            }
            Button("IMPORTAR RESPALDO") {
                importText = ""
                importFailed = false
                showImport = true
            }
            .buttonStyle(MetalButtonStyle())
            Text("Este panel guarda y organiza tus ajustes para copiarlos al juego a mano. No modifica el juego.")
                .font(.system(size: 12, design: .rounded))
                .foregroundStyle(Color.iceBlue.opacity(0.8))
        }
        .panelCard()
    }

    private var importSheet: some View {
        ZStack {
            Chrome.panel.ignoresSafeArea()
            VStack(spacing: 14) {
                SectionTitle(text: "IMPORTAR RESPALDO")
                TextEditor(text: $importText)
                    .scrollContentBackground(.hidden)
                    .foregroundStyle(Color.iceBlue)
                    .frame(minHeight: 220)
                    .padding(8)
                    .background(RoundedRectangle(cornerRadius: 14).fill(Chrome.dark))
                    .overlay(RoundedRectangle(cornerRadius: 14).stroke(Color.iceBlue.opacity(0.35), lineWidth: 1))
                if importFailed {
                    Text("Texto no válido")
                        .font(.system(size: 13, weight: .bold, design: .rounded))
                        .foregroundStyle(Color.iceBlue)
                }
                HStack(spacing: 10) {
                    Button("PEGAR") { importText = UIPasteboard.general.string ?? "" }
                        .buttonStyle(MetalButtonStyle())
                    Button("IMPORTAR") {
                        if store.importJSON(importText) {
                            importFailed = false
                            showImport = false
                        } else {
                            importFailed = true
                        }
                    }
                    .buttonStyle(MetalButtonStyle())
                    Button("CERRAR") { showImport = false }
                        .buttonStyle(MetalButtonStyle())
                }
                Spacer()
            }
            .padding(20)
        }
    }
}

#Preview { PanelView() }
