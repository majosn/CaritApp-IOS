//
//  EstudiosUbiView.swift
//  caritaap2.0
//
//  Created by Alumno on 07/10/26.
//




import SwiftUI
import Supabase
import CoreLocation

struct EstudiosUbiView: View {

    @Environment(\.dismiss) var dismiss

    @StateObject private var ubicacionManager = UbicacionManager()

    @State private var parroquias: [Parroquia] = []
    @State private var cargando = true
    @State private var errorMensaje = ""

    @State private var decanatos: [Decanato] = []
    @State private var mostrarDecanatos = false
    @State private var cargandoDecanatos = false
    @State private var errorDecanatos = ""

    // Las distancias empiezan desactivadas.
    @State private var mostrarDistancias = false

    // Control de los anuncios de voz.
    @State private var anuncioInicialRealizado = false
    @State private var ultimoIdAnunciado: String?

    private let instrucciones = """
    Estás en la sección de Estudios.
    Aquí puedes consultar las parroquias que ofrecen servicios de estudios.
    Toca Cerca de mí para encontrar las ubicaciones más cercanas a ti.
    También puedes seleccionar Otra ubicación para consultar las parroquias por decanato.
    En cada tarjeta encontrarás la dirección, los teléfonos y un botón para abrir la ubicación en Apple Maps.
    Puedes utilizar el botón Agendar para solicitar una cita.
    """

    // Calcular la distancia entre el usuario y una parroquia.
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

    // Ordenar únicamente cuando se activa "Cerca de mi".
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

    // Anunciar la primera parroquia disponible.
    private func anunciarPrimeraParroquia(incluirInstrucciones: Bool = false) {

        guard let primeraParroquia = parroquiasOrdenadas.first else {

            if incluirInstrucciones {

                VozManager.shared.hablar(
                    instrucciones + " No hay ubicaciones disponibles.",
                    pantalla: "estudiosUbi"
                )

            } else if ultimoIdAnunciado != "sin-ubicaciones" {

                ultimoIdAnunciado = "sin-ubicaciones"

                VozManager.shared.hablar(
                    "No hay ubicaciones disponibles para esta selección.",
                    pantalla: "estudiosUbi"
                )
            }

            return
        }

        // Evitar repetir el anuncio de la misma parroquia.
        guard ultimoIdAnunciado != primeraParroquia.id else {
            return
        }

        ultimoIdAnunciado = primeraParroquia.id

        let nombre = primeraParroquia.nombre ?? "Centro de estudios"

        let direccion: String

        if let textoDireccion = primeraParroquia.direccion,
           !textoDireccion.isEmpty {
            direccion = "Su dirección es: \(textoDireccion)."
        } else {
            direccion = ""
        }

        let distancia: String

        if mostrarDistancias,
           let metros = calcularDistancia(primeraParroquia) {

            distancia = "Está a \(String(format: "%.1f", metros / 1000)) kilómetros de ti."

        } else {
            distancia = ""
        }

        let mensaje = """
        La primera ubicación disponible es \(nombre).
        \(direccion)
        \(distancia)
        """

        if incluirInstrucciones {

            VozManager.shared.hablar(
                instrucciones + " " + mensaje,
                pantalla: "estudiosUbi"
            )

        } else {

            VozManager.shared.hablar(
                mensaje,
                pantalla: "estudiosUbi"
            )
        }
    }

    var body: some View {

        ZStack {
            Color(.systemGray6).ignoresSafeArea()

            VStack(spacing: 15) {

                Text("Estudios")
                    .font(.title)
                    .fontWeight(.bold)
                    .foregroundColor(.white)
                    .frame(width: 330, height: 70)
                    .background(
                        RoundedRectangle(cornerRadius: 20)
                            .fill(Color.indigo)
                    )
                    .shadow(
                        color: .gray.opacity(0.3),
                        radius: 5,
                        x: 0,
                        y: 3
                    )
                    .padding(.top, 8)

                HStack(spacing: 15) {

                    // BOTÓN CERCA DE MÍ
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

                    // BOTÓN OTRA UBICACIÓN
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

                // Mostrar errores del GPS.
                if let error = ubicacionManager.errorUbicacion {

                    Text(error)
                        .font(.caption)
                        .foregroundColor(.red)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal)
                }

                ScrollView {

                    VStack(spacing: 15) {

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

                                    Text(parroquia.nombre ?? "Centro de estudios")
                                        .font(.headline)
                                        .foregroundColor(.black)

                                    if let direccion = parroquia.direccion,
                                       !direccion.isEmpty {

                                        Text(direccion)
                                            .font(.subheadline)
                                            .foregroundColor(.gray)
                                    }

                                    // Mostrar distancia solo si se activó
                                    // el botón "Cerca de mi".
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
                                                string: "https://maps.apple.com/?ll=\(coordenadas.latitud),\(coordenadas.longitud)&z=18&q=\((parroquia.nombre ?? "Centro de estudios").addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? "Centro")"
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
                                .padding(15)
                                .background(
                                    RoundedRectangle(cornerRadius: 20)
                                        .fill(Color.white)
                                )
                                .shadow(
                                    color: .gray.opacity(0.3),
                                    radius: 5
                                )
                            }
                        }

                        NavigationLink(
                            destination: ConsultasAgendarView()
                        ) {

                            Text("Agendar")
                                .font(.headline)
                                .foregroundColor(.black)
                                .padding(.horizontal, 35)
                                .padding(.vertical, 10)
                                .background(Capsule().fill(Color.white))
                                .shadow(
                                    color: .gray.opacity(0.3),
                                    radius: 5
                                )
                        }
                        .padding(.top, 12)
                    }
                    .padding(15)
                }

                Spacer()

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

        // Ventana para seleccionar decanato.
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

        // Cargar parroquias al entrar.
        .task {
            await cargarParroquias()
        }

        // Si cambia la ubicación, anunciar la primera parroquia
        // solamente cuando "Cerca de mi" esté activado.
        .onChange(of: ubicacionManager.ubicacionActual?.coordinate.latitude) { _, _ in

            if anuncioInicialRealizado && mostrarDistancias {
                anunciarPrimeraParroquia()
            }
        }

        // Detener la voz al salir de esta pantalla.
        .onDisappear {
            VozManager.shared.detenerAlSalir(pantalla: "estudiosUbi")
        }
    }

    // Cargar decanatos desde Supabase.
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

    // Cargar parroquias desde Supabase.
    func cargarParroquias(decanato: String? = nil) async {

        cargando = true
        errorMensaje = ""

        do {

            let relaciones: [ServicioParroquia] =
                try await SupabaseManager.shared.client
                    .from("serv_parroquia")
                    .select("id")
                    .in("clave", values: ["S7", "S19"])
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

            print("Error al cargar estudios: \(error)")
        }

        cargando = false

        // Anunciar instrucciones y primera parroquia al entrar.
        if !anuncioInicialRealizado {

            anuncioInicialRealizado = true
            anunciarPrimeraParroquia(incluirInstrucciones: true)

        } else {

            // Anunciar la primera parroquia de una nueva selección.
            ultimoIdAnunciado = nil
            anunciarPrimeraParroquia()
        }
    }

    // Convertir las coordenadas almacenadas en Supabase.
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
    EstudiosUbiView()
}
