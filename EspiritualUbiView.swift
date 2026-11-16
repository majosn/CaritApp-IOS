//
//  EspiritualUbiView.swift
//  caritaap2.0
//
//  Created by Alumno on 07/10/26.
//




import SwiftUI
import Supabase
import CoreLocation

struct EspiritualUbiView: View {

    @Environment(\.dismiss) var dismiss

    @StateObject private var ubicacionManager = UbicacionManager()

    @AppStorage("sonidoOrientativo") private var sonidoOrientativo = true

    @State private var instruccionesLeidas = false
    @State private var anuncioInicialRealizado = false
    @State private var cargaInicialCompletada = false
    @State private var tareaAnuncioInicial: Task<Void, Never>?

    @State private var parroquias: [Parroquia] = []
    @State private var cargando = true
    @State private var errorMensaje = ""

    @State private var decanatos: [Decanato] = []
    @State private var mostrarDecanatos = false
    @State private var cargandoDecanatos = false
    @State private var errorDecanatos = ""

    @State private var mostrarDistancias = false

    // MARK: - Instrucciones de voz

    private let pantalla = "espiritualUbi"

    private let instrucciones = """
    Estás en la sección de apoyo espiritual.
    Aquí puedes consultar las parroquias que ofrecen este servicio.
    Toca Cerca de mí para encontrar las ubicaciones más próximas a ti,
    o Otra ubicación para seleccionar un decanato.
    También puedes utilizar el botón Agendar para solicitar una cita.
    """

    private func leerInstrucciones() {

        guard !instruccionesLeidas else { return }

        instruccionesLeidas = true

        VozManager.shared.hablar(
            instrucciones,
            pantalla: pantalla
        )
    }

    private func anunciarPrimeraUbicacion() {

        guard !cargando,
              let primeraParroquia = parroquiasOrdenadas.first else {
            return
        }

        let nombre = primeraParroquia.nombre ?? "Parroquia sin nombre"

        VozManager.shared.hablar(
            "La primera ubicación disponible es: \(nombre).",
            pantalla: pantalla
        )
    }

    // Esperar antes de anunciar la primera ubicación.

    private func programarAnuncioInicial() {

        guard !anuncioInicialRealizado,
              sonidoOrientativo else {
            return
        }

        anuncioInicialRealizado = true

        tareaAnuncioInicial?.cancel()

        tareaAnuncioInicial = Task {

            do {
                try await Task.sleep(nanoseconds: 18_000_000_000)
            } catch {
                return
            }

            guard !Task.isCancelled,
                  sonidoOrientativo else {
                return
            }

            anunciarPrimeraUbicacion()
        }
    }

    // MARK: - Calcular distancia

    private func calcularDistancia(
        _ parroquia: Parroquia
    ) -> CLLocationDistance? {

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

                Text("Espiritual")
                    .font(.title)
                    .fontWeight(.bold)
                    .foregroundColor(.white)
                    .frame(width: 330, height: 70)
                    .background(
                        RoundedRectangle(cornerRadius: 20)
                            .fill(Color.purple)
                    )
                    .shadow(
                        color: .gray.opacity(0.3),
                        radius: 5,
                        x: 0,
                        y: 3
                    )
                    .padding(.top, 8)

                // Botones de ubicación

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

                // Error de ubicación

                if let errorUbicacion = ubicacionManager.errorUbicacion,
                   !errorUbicacion.isEmpty {

                    Text(errorUbicacion)
                        .font(.caption)
                        .foregroundColor(.red)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal)
                }

                // Lista de parroquias

                ScrollView {

                    VStack(alignment: .leading, spacing: 15) {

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

                                VStack(alignment: .leading, spacing: 6) {

                                    Text(parroquia.nombre ?? "Parroquia")
                                        .font(.headline)
                                        .foregroundColor(.black)

                                    // Dirección

                                    if let direccion = parroquia.direccion,
                                       !direccion.isEmpty {

                                        Text(direccion)
                                            .font(.subheadline)
                                            .foregroundColor(.gray)
                                    }

                                    // Distancia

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

                                    if let coordenadas = obtenerCoordenadas(
                                        parroquia.coordenadas
                                    ) {

                                        Link(
                                            destination: URL(
                                                string: "https://maps.apple.com/?ll=\(coordenadas.latitud),\(coordenadas.longitud)&z=18&q=\((parroquia.nombre ?? "Parroquia").addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? "Parroquia")"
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
                                                .frame(width: 36, height: 36)
                                            }
                                            .foregroundColor(.black)
                                        }
                                    }
                                }
                                .padding(15)
                                .frame(
                                    maxWidth: .infinity,
                                    alignment: .leading
                                )
                                .background(
                                    RoundedRectangle(cornerRadius: 16)
                                        .fill(Color.white)
                                )
                                .shadow(
                                    color: .gray.opacity(0.15),
                                    radius: 5,
                                    x: 0,
                                    y: 2
                                )
                            }
                        }

                        // Botón Agendar

                        NavigationLink(
                            destination: EspiritualAgendarView()
                        ) {

                            Text("Agendar")
                                .font(.headline)
                                .foregroundColor(.black)
                                .padding(.horizontal, 35)
                                .padding(.vertical, 10)
                                .background(
                                    Capsule().fill(Color.white)
                                )
                                .shadow(
                                    color: .gray.opacity(0.3),
                                    radius: 5
                                )
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.top, 12)
                    }
                    .padding(15)
                    .background(
                        RoundedRectangle(cornerRadius: 20)
                            .fill(Color.white)
                    )
                    .padding(.horizontal)
                    .shadow(
                        color: .gray.opacity(0.3),
                        radius: 5
                    )
                }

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

                                tareaAnuncioInicial?.cancel()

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

        // MARK: - Control de voz

        .onAppear {
            leerInstrucciones()
        }

        .onDisappear {

            tareaAnuncioInicial?.cancel()

            VozManager.shared.detenerAlSalir(
                pantalla: pantalla
            )
        }

        .onChange(of: sonidoOrientativo) { nuevoValor in

            if nuevoValor {

                instruccionesLeidas = false
                anuncioInicialRealizado = false

                tareaAnuncioInicial?.cancel()

                leerInstrucciones()

                if !cargando {
                    programarAnuncioInicial()
                }

            } else {

                tareaAnuncioInicial?.cancel()

                VozManager.shared.detener()
            }
        }

        // Anunciar la primera parroquia después de las instrucciones.

        .onChange(of: cargando) { estaCargando in

            if !estaCargando {

                if !cargaInicialCompletada {

                    cargaInicialCompletada = true
                    programarAnuncioInicial()

                } else {

                    anunciarPrimeraUbicacion()
                }
            }
        }

        // Anunciar cuando cambia la ubicación del usuario.

        .onChange(of: ubicacionManager.ubicacionActual?.coordinate.latitude) { _ in

            if !cargando &&
                mostrarDistancias &&
                anuncioInicialRealizado {

                tareaAnuncioInicial?.cancel()

                anunciarPrimeraUbicacion()
            }
        }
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

            let relaciones: [ServicioParroquia] =
                try await SupabaseManager.shared.client
                    .from("serv_parroquia")
                    .select("id")
                    .eq("clave", value: "S18")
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

                    consulta = consulta.eq(
                        "decanato",
                        value: decanato
                    )
                }

                parroquias = try await consulta
                    .execute()
                    .value
            }

        } catch {

            errorMensaje = "No se pudieron cargar las ubicaciones."

            print(
                "Error al cargar ubicaciones espirituales: \(error)"
            )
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
        EspiritualUbiView()
    }
}
