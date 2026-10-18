//
//  EspiritualUbiView.swift
//  caritaap2.0
//
//  Created by Alumno on 07/10/26.
//


import SwiftUI
import Supabase

struct EspiritualUbiView: View {
    @Environment(\.dismiss) var dismiss

    @State private var parroquias: [Parroquia] = []
    @State private var cargando = true
    @State private var errorMensaje = ""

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

                HStack(spacing: 15) {
                    Button("Cerca de mi") {}
                        .font(.subheadline)
                        .fontWeight(.medium)
                        .padding(.horizontal, 20)
                        .padding(.vertical, 10)
                        .background(Capsule().fill(Color.white))
                        .foregroundColor(.black)
                        .shadow(color: .gray.opacity(0.3), radius: 5)

                    Button("Otra ubicación") {}
                        .font(.subheadline)
                        .fontWeight(.medium)
                        .padding(.horizontal, 20)
                        .padding(.vertical, 10)
                        .background(Capsule().fill(Color.white))
                        .foregroundColor(.black)
                        .shadow(color: .gray.opacity(0.3), radius: 5)
                }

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
                            ForEach(parroquias) { parroquia in
                                VStack(alignment: .leading, spacing: 6) {
                                    Text(parroquia.nombre ?? "Parroquia")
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
                    .eq("clave", value: "S18")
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
            print(
                "Error al cargar ubicaciones espirituales: \(error)"
            )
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
    EspiritualUbiView()
}
