//
//  DespensasUbiView.swift
//  caritaap2.0
//
//  Created by Alumno on 07/10/26.
//



import SwiftUI
import Supabase

struct Parroquia: Codable, Identifiable {
    let id: String
    let nombre: String?
    let direccion: String?
    let telefono1: String?
    let telefono2: String?
    let coordenadas: String?
}

struct ServicioParroquia: Codable {
    let id: String
}

struct DespensasUbiView: View {
    @Environment(\.dismiss) var dismiss

    @State private var parroquias: [Parroquia] = []
    @State private var cargando = true
    @State private var errorMensaje = ""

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

                HStack(spacing: 15) {
                    Button("Cerca de mí") {
                        // Después agregaremos la búsqueda por cercanía.
                    }
                    .font(.subheadline)
                    .fontWeight(.medium)
                    .padding(.horizontal, 20)
                    .padding(.vertical, 10)
                    .background(Capsule().fill(Color.white))
                    .foregroundColor(.black)
                    .shadow(color: .gray.opacity(0.3), radius: 5)

                    Button("Otra ubicación") {
                        // Después agregaremos esta función.
                    }
                    .font(.subheadline)
                    .fontWeight(.medium)
                    .padding(.horizontal, 20)
                    .padding(.vertical, 10)
                    .background(Capsule().fill(Color.white))
                    .foregroundColor(.black)
                    .shadow(color: .gray.opacity(0.3), radius: 5)
                }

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
                            ForEach(parroquias) { parroquia in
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

                HStack(spacing: 20) {
                    Button(action: { dismiss() }) {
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
                // Obtener los datos de las parroquias.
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
            errorMensaje = """
            No se pudieron cargar las ubicaciones:
            \(error.localizedDescription)
            """
            print("Error de Supabase: \(error)")
        }

        cargando = false
    }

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
