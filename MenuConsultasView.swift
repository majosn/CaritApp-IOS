//
//  MenuConsultasView.swift
//  caritaap2.0
//
//  Created by Alumno on 07/10/26.
//

import SwiftUI

struct MenuConsultasView: View {

    @Environment(\.dismiss) var dismiss

    // El ajuste se comparte con las demás pantallas y se conserva.
    @AppStorage("sonidoOrientativo") private var sonidoOrientativo = true

    // Evita repetir automáticamente las instrucciones al regresar.
    @State private var instruccionesLeidas = false

    // Instrucciones de esta pantalla.
    private let instrucciones = """
    Estás en la sección de Consultas.
    Aquí encontrarás cuatro opciones:
    Consultas, el botón amarillo.
    Especialistas, el botón verde.
    Rehabilitación, el botón azul.
    Y Estudios, el botón morado.
    Selecciona la opción que necesites para consultar las ubicaciones disponibles.
    """

    var body: some View {
        ZStack {
            Color(.systemGray6).ignoresSafeArea()

            VStack {

                // Switch Superior
                HStack {
                    Spacer()

                    Toggle("Sonido Orientativo", isOn: $sonidoOrientativo)
                        .fixedSize()
                        .padding(8)
                        .background(Capsule().fill(Color.white))
                        .padding(.trailing)
                        .shadow(color: .gray.opacity(0.3), radius: 5)
                }

                Spacer()

                VStack(spacing: 20) {

                    // BOTÓN 1: Consultas
                    NavigationLink(destination: ConsultasUbiView()) {
                        VStack {
                            ZStack {
                                RoundedRectangle(cornerRadius: 20).fill(Color.yellow)
                                    .frame(width: 325, height: 75)

                                Text("Consultas ->")
                                    .fontWeight(.bold)
                                    .foregroundColor(.white)
                            }
                        }
                        .padding()
                        .background(Color.white)
                        .cornerRadius(20)
                        .shadow(color: .gray.opacity(0.3), radius: 5)
                    }

                    // BOTÓN 2: Especialistas
                    NavigationLink(destination: EspecialistasUbiView()) {
                        VStack {
                            ZStack {
                                RoundedRectangle(cornerRadius: 20).fill(Color.green)
                                    .frame(width: 325, height: 75)

                                Text("Especialistas ->")
                                    .fontWeight(.bold)
                                    .foregroundColor(.white)
                            }
                        }
                        .padding()
                        .background(Color.white)
                        .cornerRadius(20)
                        .shadow(color: .gray.opacity(0.3), radius: 5)
                    }

                    // BOTÓN 3: Rehabilitación
                    NavigationLink(destination: RehabilitacionUbiView()) {
                        VStack {
                            ZStack {
                                RoundedRectangle(cornerRadius: 20).fill(Color.teal)
                                    .frame(width: 325, height: 75)

                                Text("Rehabilitacion ->")
                                    .fontWeight(.bold)
                                    .foregroundColor(.white)
                            }
                        }
                        .padding()
                        .background(Color.white)
                        .cornerRadius(20)
                        .shadow(color: .gray.opacity(0.3), radius: 5)
                    }

                    // BOTÓN 4: Estudios
                    NavigationLink(destination: EstudiosUbiView()) {
                        VStack {
                            ZStack {
                                RoundedRectangle(cornerRadius: 20).fill(Color.indigo)
                                    .frame(width: 325, height: 75)

                                Text("Estudios ->")
                                    .fontWeight(.bold)
                                    .foregroundColor(.white)
                            }
                        }
                        .padding()
                        .background(Color.white)
                        .cornerRadius(20)
                        .shadow(color: .gray.opacity(0.3), radius: 5)
                    }
                }

                Spacer()

                // Barra Inferior de Navegación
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
            }
        }
        .navigationBarBackButtonHidden(true)

        // Leer las instrucciones al entrar.
        .onAppear {
            if !instruccionesLeidas {
                instruccionesLeidas = true

                VozManager.shared.hablar(
                    instrucciones,
                    pantalla: "menuConsultas"
                )
            }
        }

        // Detener la voz al salir de esta pantalla.
        .onDisappear {
            VozManager.shared.detenerAlSalir(pantalla: "menuConsultas")
        }

        // Controlar el interruptor de Sonido Orientativo.
        .onChange(of: sonidoOrientativo) { _, nuevoValor in

            if nuevoValor {
                VozManager.shared.hablar(
                    instrucciones,
                    pantalla: "menuConsultas"
                )
            } else {
                VozManager.shared.detener()
            }
        }
    }
}

#Preview {
    MenuConsultasView()
}
