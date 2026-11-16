
//
//  DespensasUbiView.swift
//  caritaap2.0
//
//  Created by Alumno on 07/10/26.
//


import SwiftUI
import Supabase
import CoreLocation

// MARK: - Modelos

struct Parroquia: Codable, Identifiable {
    let id: String
    let nombre: String?
    let direccion: String?
    let telefono1: String?
    let telefono2: String?
    let coordenadas: String?
    let decanato: String?
}

struct ServicioParroquia: Codable {
    let id: String
}

struct Decanato: Codable, Identifiable {
    let id_decanato: String
    let zona: String?

    var id: String {
        id_decanato
    }
}

// MARK: - Vista principal

struct DespensasUbiView: View {

    @Environment(\.dismiss) var dismiss

    @AppStorage("sonidoOrientativo") private var sonidoOrientativo = true

    @StateObject private var ubicacionManager = UbicacionManager()

    @State private var parroquias: [Parroquia] = []
    @State private var cargando = true
    @State private var errorMensaje = ""

    @State private var decanatos: [Decanato] = []
    @State private var mostrarDecanatos = false
    @State private var cargandoDecanatos = false
    @State private var errorDecanatos = ""

    @State private var mostrarDistancias = false

    // Estados de voz orientativa
    @State private var instruccionesLeidas = false
    @State private var anuncioInicialRealizado = false
    @State private var cargaInicialCompletada = false
    @State private var tareaAnuncioInicial: Task<Void, Never>?

    private let identificadorPantalla = "despensasUbi"

    private let instrucciones = """
    Estás en la sección de Despensas.
    Aquí puedes consultar las parroquias que ofrecen este servicio.
    Usa el botón Cerca de mí para encontrar las ubicaciones más cercanas.
    También puedes seleccionar Otra ubicación para buscar por decanato.
    """

    // MARK: - Calcular distancia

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

    // MARK: - Ordenar parroquias por distancia

    private var parroquiasOrdenadas: [Parroquia] {

        guard mostrarDistancias,
              ubicacionManager.ubicacionActual != nil else {
            return parroquias
        }

        return parroquias.sorted { primera, segunda in

            let distanciaPrimera = calcularDistancia(primera)
            let distanciaSegunda = calcularDistancia(segunda)

            if distanciaPrimera == nil {
                return false
            }

            if distanciaSegunda == nil {
                return true
            }

            return distanciaPrimera! < distanciaSegunda!
        }
    }

    // MARK: - Interfaz

    var body: some View {

        ZStack {

            Color(.systemGray6).ignoresSafeArea()

            VStack(spacing: 15) {

                Text("Despensas")
                    .font(.title)
                    .fontWeight(.bold)
                    .foregroundColor(.white)
                    .frame(width: 330, height: 70)
                    .background(
                        RoundedRectangle(cornerRadius: 20)
                            .fill(Color.yellow)
                    )
                    .shadow(color: .gray.opacity(0.3), radius: 5)
                    .padding(.top, 8)

                // Botones de ubicación

                HStack(spacing: 15) {

                    Button("Cerca de mí") {

                        mostrarDistancias = true

                        if ubicacionManager.permisoConcedido {
                            ubicacionManager.obtenerUbicacion()
                        } else {
                            ubicacionManager.solicitarPermiso()
                        }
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

                // Error de ubicación

                if let errorUbicacion = ubicacionManager.errorUbicacion,
                   !errorUbicacion.isEmpty {

                    Text(errorUbicacion)
                        .font(.caption)
                        .foregroundColor(.red)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal)
                }

                // Estados de carga y resultados

                if cargando {

                    ProgressView("Cargando ubicaciones...")
                        .padding()

                } else if !errorMensaje.isEmpty {

                    Text(errorMensaje)
                        .foregroundColor(.red)
                        .padding()

                } else if parroquias.isEmpty {

                    Text("No hay ubicaciones disponibles.")
                        .foregroundColor(.gray)
                        .padding()

                } else {

                    ScrollView {

                        VStack(alignment: .leading, spacing: 15) {

                            ForEach(parroquiasOrdenadas) { parroquia in

                                VStack(alignment: .leading, spacing: 8) {

                                    Text(
                                        parroquia.nombre
                                        ?? "Parroquia sin nombre"
                                    )
                                    .font(.headline)
                                    .foregroundColor(.black)

                                    if let direccion = parroquia.direccion,
                                       !direccion.isEmpty {

                                        Text(direccion)
                                            .font(.subheadline)
                                            .foregroundColor(.gray)
                                    }

                                    // Distancia desde la ubicación actual

                                    if mostrarDistancias,
                                       let distancia = calcularDistancia(parroquia) {

                                        Text("A \(String(format: "%.1f", distancia / 1000)) km de ti")
                                            .font(.subheadline)
                                            .fontWeight(.semibold)
                                            .foregroundColor(.green)
                                    }

                                    // Teléfono principal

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

                                    // Teléfono alternativo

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

                                    // Ubicación en Apple Maps

                                    HStack {

                                        Spacer()

                                        if let coordenadas = obtenerCoordenadas(
                                            parroquia.coordenadas
                                        ) {

                                            Link(
                                                destination: URL(
                                                    string: "https://maps.apple.com/?ll=\(coordenadas.latitud),\(coordenadas.longitud)&z=18&q=\((parroquia.nombre ?? "Parroquia").addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? "Parroquia")"
                                                )!
                                            ) {

                                                Image(
                                                    systemName: "mappin.circle.fill"
                                                )
                                                .resizable()
                                                .frame(
                                                    width: 36,
                                                    height: 36
                                                )
                                                .foregroundColor(.black)
                                            }

                                        } else {

                                            Text("Sin coordenadas válidas")
                                                .font(.caption)
                                                .foregroundColor(.gray)
                                        }
                                    }
                                }
                                .padding(20)
                                .frame(
                                    maxWidth: .infinity,
                                    alignment: .leading
                                )
                                .background(
                                    RoundedRectangle(cornerRadius: 20)
                                        .fill(Color.white)
                                )

                                Divider()
                                    .padding(.vertical, 4)
                            }
                        }
                        .padding(.horizontal)
                        .shadow(
                            color: .gray.opacity(0.2),
                            radius: 5
                        )
                    }
                }

                // Botón solicitar

                NavigationLink(destination: DespensaSolicitarView()) {

                    Text("Solicitar")
                        .font(.headline)
                        .foregroundColor(.black)
                        .padding(.horizontal, 35)
                        .padding(.vertical, 10)
                        .background(Capsule().fill(Color.white))
                        .shadow(color: .gray.opacity(0.3), radius: 5)
                }
                .padding(.top, 12)

                Spacer()

                // Botones inferiores

                HStack(spacing: 20) {

                    Button(action: {
                        dismiss()
                    }) {

                        HStack(spacing: 6) {

                            Image(systemName: "chevron.left")
                            Text("Volver")
                        }
                        .fontWeight(.medium)
                        .padding(.horizontal, 22)
                        .padding(.vertical, 10)
                        .background(Capsule().fill(Color.white))
                        .foregroundColor(.black)
                        .shadow(color: .gray.opacity(0.3), radius: 5)
                    }

                    Link(destination: URL(string: "tel:2221234567")!) {

                        HStack(spacing: 6) {

                            Image(systemName: "phone.fill")
                            Text("Llamar")
                        }
                        .fontWeight(.medium)
                        .padding(.horizontal, 22)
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

        // MARK: - Voz orientativa

        .onAppear {

            if !instruccionesLeidas {

                instruccionesLeidas = true

                VozManager.shared.hablar(
                    instrucciones,
                    pantalla: identificadorPantalla
                )
            }
        }

        .onDisappear {

            tareaAnuncioInicial?.cancel()

            VozManager.shared.detenerAlSalir(
                pantalla: identificadorPantalla
            )
        }

        .onChange(of: sonidoOrientativo) { _, nuevoValor in

            if nuevoValor {

                VozManager.shared.hablar(
                    instrucciones,
                    pantalla: identificadorPantalla
                )

            } else {

                VozManager.shared.detener()
            }
        }

        .onChange(of: cargando) { _, nuevoValor in

            if !nuevoValor {

                if !cargaInicialCompletada {

                    cargaInicialCompletada = true
                    programarAnuncioInicial()

                } else {

                    anunciarPrimeraParroquia()
                }
            }
        }

        .onChange(of: ubicacionManager.ubicacionActual?.coordinate.latitude) { _, _ in

            if mostrarDistancias && anuncioInicialRealizado {
                anunciarPrimeraParroquia()
            }
        }

        // MARK: - Ventana de selección de decanatos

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

        // Carga inicial de parroquias

        .task {
            await cargarParroquias()
        }
    }

    // MARK: - Funciones de voz

    private func programarAnuncioInicial() {

        tareaAnuncioInicial?.cancel()

        tareaAnuncioInicial = Task {

            do {
                try await Task.sleep(nanoseconds: 18_000_000_000)
            } catch {
                return
            }

            guard !Task.isCancelled else {
                return
            }

            anunciarPrimeraParroquia()
        }
    }

    private func anunciarPrimeraParroquia() {

        guard sonidoOrientativo,
              !UIAccessibility.isVoiceOverRunning,
              !parroquias.isEmpty else {
            return
        }

        guard let primeraParroquia = parroquiasOrdenadas.first else {
            return
        }

        anuncioInicialRealizado = true

        let nombre = primeraParroquia.nombre ?? "Parroquia sin nombre"

        VozManager.shared.hablar(
            "La primera ubicación disponible es \(nombre).",
            pantalla: identificadorPantalla
        )
    }

    // MARK: - Cargar decanatos desde Supabase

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

    // MARK: - Cargar parroquias desde Supabase

    func cargarParroquias(decanato: String? = nil) async {

        cargando = true
        errorMensaje = ""

        do {

            // Buscar parroquias con los servicios S14 o S15.

            let relaciones: [ServicioParroquia] =
                try await SupabaseManager.shared.client
                    .from("serv_parroquia")
                    .select("id")
                    .in("clave", values: ["S14", "S15"])
                    .execute()
                    .value

            // Eliminar identificadores repetidos.

            let ids = Array(Set(relaciones.map { $0.id }))

            if ids.isEmpty {

                parroquias = []

            } else {

                // Si se seleccionó un decanato, filtrar por él.

                if let decanato = decanato {

                    parroquias = try await SupabaseManager.shared.client
                        .from("parroquia")
                        .select(
                            "id, nombre, direccion, telefono1, telefono2, coordenadas, decanato"
                        )
                        .in("id", values: ids)
                        .eq("decanato", value: decanato)
                        .execute()
                        .value

                } else {

                    // Cargar todas las parroquias con esos servicios.

                    parroquias = try await SupabaseManager.shared.client
                        .from("parroquia")
                        .select(
                            "id, nombre, direccion, telefono1, telefono2, coordenadas, decanato"
                        )
                        .in("id", values: ids)
                        .execute()
                        .value
                }
            }

        } catch {

            errorMensaje = """
            No se pudieron cargar las ubicaciones:
            \(error.localizedDescription)
            """

            print("Error de Supabase: \(error)")
        }

        cargando = false
    }

    // MARK: - Obtener coordenadas

    func obtenerCoordenadas(
        _ texto: String?
    ) -> (latitud: Double, longitud: Double)? {

        guard let texto = texto else {
            return nil
        }

        // Supabase devuelve: (longitud,latitud)

        let limpio = texto
            .replacingOccurrences(of: "(", with: "")
            .replacingOccurrences(of: ")", with: "")

        let partes = limpio.split(separator: ",")

        guard partes.count == 2,
              let longitud = Double(
                partes[0].trimmingCharacters(in: .whitespaces)
              ),
              let latitud = Double(
                partes[1].trimmingCharacters(in: .whitespaces)
              ) else {

            return nil
        }

        return (
            latitud: latitud,
            longitud: longitud
        )
    }
}

#Preview {
    NavigationStack {
        DespensasUbiView()
    }
}
