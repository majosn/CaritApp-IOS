//
//  EstanciasUbiView.swift
//  caritaap2.0
//
//  Created by Alumno on 07/10/26.
//




import SwiftUI
import Supabase

struct EstanciasUbiView: View {
    @Environment(\.dismiss) var dismiss

    @State private var parroquias: [Parroquia] = []
    @State private var cargando = true
    @State private var errorMensaje = ""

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
                            ForEach(parroquias) { parroquia in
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
        .task {
            await cargarParroquias()
        }
    }

    func cargarParroquias() async {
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
                parroquias = try await SupabaseManager.shared.client
                    .from("parroquia")
                    .select(
                        "id, nombre, direccion, telefono1, telefono2, coordenadas"
                    )
                    .in("id", values: ids)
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
