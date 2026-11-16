//
//  EstanciasUbiView.swift
//  caritaap2.0
//
//  Created by Alumno on 07/10/26.
//





import SwiftUI
import Supabase
import CoreLocation

struct EstanciasUbiView: View {
    @Environment(\.dismiss) var dismiss

    @StateObject private var ubicacionManager = UbicacionManager()

    @AppStorage("sonidoOrientativo") private var sonidoOrientativo = true

    @State private var parroquias: [Parroquia] = []
    @State private var cargando = true
    @State private var errorMensaje = ""

    @State private var decanatos: [Decanato] = []
    @State private var mostrarDecanatos = false
    @State private var cargandoDecanatos = false
    @State private var errorDecanatos = ""

    @State private var mostrarDistancias = false

    @State private var instruccionesLeidas = false
    @State private var anuncioInicialRealizado = false
    @State private var cargaInicialCompletada = false
    @State private var tareaAnuncioInicial: Task<Void, Never>?

    private let pantalla = "estanciasUbi"

    private func calcularDistancia(_ parroquia: Parroquia) -> CLLocationDistance? {
        guard let ubicacionUsuario = ubicacionManager.ubicacionActual,
              let coordenadas = obtenerCoordenadas(parroquia.coordenadas) else {
            return nil
        }

        let ubicacionParroquia = CLLocation(
            latitude: coordenadas.latitud,
            longitude: coordenadas.longitud
        )

        return ubicacionUsuario.distance(from: ubicacionParroquia)
    }

    private var parroquiasOrdenadas: [Parroquia] {
        guard mostrarDistancias,
              ubicacionManager.ubicacionActual != nil else {
            return parroquias
        }

        return parroquias.sorted { primera, segunda in
            let distanciaPrimera = calcularDistancia(primera)
            let distanciaSegunda = calcularDistancia(segunda)

            if distanciaPrimera == nil { return false }
            if distanciaSegunda == nil { return true }

            return distanciaPrimera! < distanciaSegunda!
        }
    }

    private func leerInstrucciones() {
        guard !instruccionesLeidas else { return }

        instruccionesLeidas = true

        VozManager.shared.hablar(
            """
            Estás en la sección de Estancias.
            Aquí puedes consultar las ubicaciones disponibles.
            Toca Cerca de mí para encontrar las estancias más cercanas a tu ubicación.
            También puedes tocar Otra ubicación para seleccionar un decanato.
            """,
            pantalla: pantalla
        )
    }

    private func anunciarPrimeraEstancia() {
        guard sonidoOrientativo,
              !UIAccessibility.isVoiceOverRunning,
              let primera = parroquiasOrdenadas.first else {
            return
        }

        var mensaje = "La primera estancia disponible es \(primera.nombre ?? "Estancia")."

        if let direccion = primera.direccion, !direccion.isEmpty {
            mensaje += " Se encuentra en \(direccion)."
        }

        VozManager.shared.hablar(mensaje, pantalla: pantalla)
    }

    private func programarAnuncioInicial() {
        guard !anuncioInicialRealizado,
              !parroquias.isEmpty else {
            return
        }

        tareaAnuncioInicial?.cancel()

        tareaAnuncioInicial = Task {
            do {
                try await Task.sleep(nanoseconds: 18_000_000_000)
            } catch {
                return
            }

            guard !Task.isCancelled else { return }

            anuncioInicialRealizado = true
            anunciarPrimeraEstancia()
        }
    }

    var body: some View {
        ZStack {
            Color(.systemGray6).ignoresSafeArea()

            VStack(spacing: 15) {
                Text("Estancias")
                    .font(.title)
                    .fontWeight(.bold)
                    .foregroundColor(.white)
                    .frame(width: 330, height: 70)
                    .background(
                        RoundedRectangle(cornerRadius: 20)
                            .fill(Color.pink)
                    )
                    .shadow(
                        color: .gray.opacity(0.3),
                        radius: 5,
                        x: 0,
                        y: 3
                    )
                    .padding(.top, 8)

                HStack(spacing: 15) {
                    Button("Cerca de mi") {
                        mostrarDistancias = true
                        ubicacionManager.solicitarPermiso()
                    }
                    .font(.subheadline)
                    .fontWeight(.medium)
                    .padding(.horizontal, 20)
                    .padding(.vertical, 10)
                    .background(Capsule().fill(Color.white))
                    .foregroundColor(.black)
                    .shadow(color: .gray.opacity(0.3), radius: 5)

                    Button("Otra ubicación") {
                        mostrarDecanatos = true
                    }
                    .font(.subheadline)
                    .fontWeight(.medium)
                    .padding(.horizontal, 20)
                    .padding(.vertical, 10)
                    .background(Capsule().fill(Color.white))
                    .foregroundColor(.black)
                    .shadow(color: .gray.opacity(0.3), radius: 5)
                }

                if let error = ubicacionManager.errorUbicacion,
                   !error.isEmpty {
                    Text(error)
                        .font(.footnote)
                        .foregroundColor(.red)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal)
                }

                ScrollView {
                    VStack(spacing: 16) {
                        if cargando {
                            ProgressView("Cargando ubicaciones...")
                                .frame(maxWidth: .infinity)
                                .padding()

                        } else if !errorMensaje.isEmpty {
                            Text(errorMensaje)
                                .foregroundColor(.red)
                                .padding()

                        } else if parroquias.isEmpty {
                            Text("No hay ubicaciones disponibles.")
                                .foregroundColor(.gray)
                                .frame(maxWidth: .infinity)
                                .padding()

                        } else {
                            ForEach(parroquiasOrdenadas) { parroquia in
                                VStack(spacing: 12) {
                                    ZStack {
                                        RoundedRectangle(cornerRadius: 20)
                                            .fill(Color.indigo)
                                            .frame(height: 50)

                                        Image("estancias")
                                            .renderingMode(.template)
                                            .resizable()
                                            .scaledToFit()
                                            .frame(height: 40)
                                            .foregroundColor(.white)
                                    }

                                    VStack(alignment: .leading, spacing: 6) {
                                        Text(parroquia.nombre ?? "Estancia")
                                            .font(.headline)
                                            .foregroundColor(.black)

                                        if let direccion = parroquia.direccion,
                                           !direccion.isEmpty {
                                            Text(direccion)
                                                .font(.subheadline)
                                                .foregroundColor(.gray)
                                        }

                                        if mostrarDistancias,
                                           let distancia = calcularDistancia(parroquia) {
                                            Text("A \(String(format: "%.1f", distancia / 1000)) km de ti")
                                                .font(.subheadline)
                                                .fontWeight(.semibold)
                                                .foregroundColor(.green)
                                        }

                                        if let telefono = parroquia.telefono1,
                                           !telefono.isEmpty {
                                            Link(
                                                "Teléfono: \(telefono)",
                                                destination: URL(
                                                    string: "tel:\(telefono)"
                                                )!
                                            )
                                            .font(.subheadline)
                                            .foregroundColor(.gray)
                                        }

                                        if let telefono = parroquia.telefono2,
                                           !telefono.isEmpty {
                                            Link(
                                                "Teléfono alternativo: \(telefono)",
                                                destination: URL(
                                                    string: "tel:\(telefono)"
                                                )!
                                            )
                                            .font(.subheadline)
                                            .foregroundColor(.gray)
                                        }

                                        if let coordenadas = obtenerCoordenadas(
                                            parroquia.coordenadas
                                        ) {
                                            Link(
                                                destination: URL(
                                                    string: "https://maps.apple.com/?ll=\(coordenadas.latitud),\(coordenadas.longitud)&z=18&q=\((parroquia.nombre ?? "Estancia").addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? "Estancia")"
                                                )!
                                            ) {
                                                HStack {
                                                    Text("Ver en Mapas")
                                                        .font(.subheadline)

                                                    Spacer()

                                                    Image(
                                                        systemName: "mappin.circle.fill"
                                                    )
                                                    .resizable()
                                                    .frame(
                                                        width: 36,
                                                        height: 36
                                                    )
                                                }
                                                .foregroundColor(.black)
                                            }
                                        }
                                    }
                                    .frame(
                                        maxWidth: .infinity,
                                        alignment: .leading
                                    )
                                }
                                .padding(15)
                                .background(Color.white)
                                .cornerRadius(20)
                                .shadow(
                                    color: .gray.opacity(0.3),
                                    radius: 5
                                )
                            }
                        }
                    }
                    .padding(15)
                    .frame(maxWidth: .infinity)
                }

                Spacer()

                HStack(spacing: 20) {
                    Button("Volver") {
                        dismiss()
                    }
                    .padding(.horizontal, 20)
                    .padding(.vertical, 10)
                    .background(Capsule().fill(Color.white))
                    .foregroundColor(.black)
                    .shadow(color: .gray.opacity(0.3), radius: 5)

                    Link(destination: URL(string: "tel:2221234567")!) {
                        HStack(spacing: 8) {
                            Image(systemName: "phone.fill")
                            Text("Llamar")
                        }
                        .padding(.horizontal, 20)
                        .padding(.vertical, 10)
                        .background(Capsule().fill(Color.white))
                        .foregroundColor(.black)
                        .shadow(color: .gray.opacity(0.3), radius: 5)
                    }
                }
                .padding(.bottom, 12)
            }
        }
        .navigationBarBackButtonHidden(true)
        .onAppear {
            leerInstrucciones()
        }
        .onChange(of: cargando) { _, nuevoValor in
            guard !nuevoValor else { return }

            if !cargaInicialCompletada {
                cargaInicialCompletada = true
                programarAnuncioInicial()
            } else if anuncioInicialRealizado {
                anunciarPrimeraEstancia()
            }
        }
        .onChange(of: ubicacionManager.ubicacionActual?.coordinate.latitude) { _, _ in
            if mostrarDistancias && anuncioInicialRealizado {
                anunciarPrimeraEstancia()
            }
        }
        .onDisappear {
            tareaAnuncioInicial?.cancel()
            VozManager.shared.detenerAlSalir(pantalla: pantalla)
        }
        .sheet(isPresented: $mostrarDecanatos) {
            NavigationStack {
                Group {
                    if cargandoDecanatos {
                        ProgressView("Cargando decanatos...")

                    } else if !errorDecanatos.isEmpty {
                        VStack(spacing: 12) {
                            Text(errorDecanatos)
                                .foregroundColor(.red)

                            Button("Intentar nuevamente") {
                                Task {
                                    await cargarDecanatos()
                                }
                            }
                        }
                        .padding()

                    } else if decanatos.isEmpty {
                        Text("No hay decanatos disponibles.")
                            .foregroundColor(.gray)

                    } else {
                        List(decanatos) { decanato in
                            Button {
                                mostrarDistancias = false
                                mostrarDecanatos = false

                                Task {
                                    await cargarParroquias(
                                        decanato: decanato.id_decanato
                                    )
                                }
                            } label: {
                                HStack {
                                    Text(decanato.id_decanato)
                                        .foregroundColor(.primary)
                                        .fontWeight(.medium)

                                    Spacer()

                                    Image(systemName: "chevron.right")
                                        .foregroundColor(.gray)
                                }
                            }
                        }
                    }
                }
                .navigationTitle("Selecciona un decanato")
                .navigationBarTitleDisplayMode(.inline)
                .toolbar {
                    ToolbarItem(placement: .topBarTrailing) {
                        Button("Cerrar") {
                            mostrarDecanatos = false
                        }
                    }
                }
            }
            .presentationDetents([.medium, .large])
            .task {
                await cargarDecanatos()
            }
        }
        .task {
            await cargarParroquias()
        }
    }

    func cargarDecanatos() async {
        cargandoDecanatos = true
        errorDecanatos = ""

        do {
            decanatos = try await SupabaseManager.shared.client
                .from("decanato")
                .select("id_decanato, zona")
                .execute()
                .value

            decanatos.sort {
                $0.id_decanato < $1.id_decanato
            }

        } catch {
            errorDecanatos = """
            No se pudieron cargar los decanatos:
            \(error.localizedDescription)
            """

            print("Error al cargar decanatos: \(error)")
        }

        cargandoDecanatos = false
    }

    func cargarParroquias(decanato: String? = nil) async {
        cargando = true
        errorMensaje = ""

        do {
            let relaciones: [ServicioParroquia] =
                try await SupabaseManager.shared.client
                    .from("serv_parroquia")
                    .select("id")
                    .eq("clave", value: "S16")
                    .execute()
                    .value

            let ids = Array(Set(relaciones.map { $0.id }))

            if ids.isEmpty {
                parroquias = []
            } else {
                var consulta = SupabaseManager.shared.client
                    .from("parroquia")
                    .select(
                        "id, nombre, direccion, telefono1, telefono2, coordenadas, decanato"
                    )
                    .in("id", values: ids)

                if let decanato = decanato {
                    consulta = consulta.eq("decanato", value: decanato)
                }

                parroquias = try await consulta
                    .execute()
                    .value
            }

        } catch {
            errorMensaje = "No se pudieron cargar las ubicaciones."
            print("Error al cargar estancias: \(error)")
        }

        cargando = false
    }

    func obtenerCoordenadas(
        _ texto: String?
    ) -> (latitud: Double, longitud: Double)? {
        guard let texto = texto else {
            return nil
        }

        let limpio = texto
            .replacingOccurrences(of: "(", with: "")
            .replacingOccurrences(of: ")", with: "")

        let partes = limpio.split(separator: ",")

        if partes.count == 2,
           let longitud = Double(partes[0]),
           let latitud = Double(partes[1]) {
            return (
                latitud: latitud,
                longitud: longitud
            )
        }

        return nil
    }
}

#Preview {
    EstanciasUbiView()
}
