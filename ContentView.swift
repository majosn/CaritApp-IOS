//
//  ContentView.swift
//  caritaap2.0
//
//  Created by Alumno on 01/10/26.
//


import SwiftUI

struct ContentView: View {
    @AppStorage("sonidoOrientativo") private var sonidoOrientativo = true
    @AppStorage("avisoPrivacidadAceptado") private var avisoPrivacidadAceptado = false

    @State private var mostrarAvisoPrivacidad = false

    private func reproducirInstrucciones() {
        guard avisoPrivacidadAceptado else { return }

        VozManager.shared.hablar(
            """
            Bienvenido a CáritApp. Para empezar, toca el botón ¡Hola! Comencemos.
            Si quieres apagar esta voz, usa el interruptor de Sonido Orientativo, arriba a la derecha.
            Para consultar el aviso de privacidad, puedes utilizar el botón correspondiente.
            """,
            pantalla: "inicio"
        )
    }

    var body: some View {
        NavigationStack {
            ZStack {
                Color(.systemGray6)
                    .ignoresSafeArea()

                VStack {
                    // Interruptor superior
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
                        Image("caritaslogo")
                            .resizable()
                            .scaledToFit()
                            .frame(height: 90)

                        Text("Ayudando hoy\nAyudando mañana")
                            .multilineTextAlignment(.center)
                            .foregroundColor(.secondary)

                        NavigationLink(destination: Frame2View()) {
                            Text("¡Hola! Comencemos ->")
                                .fontWeight(.bold)
                                .foregroundColor(.white)
                                .padding()
                                .frame(maxWidth: .infinity)
                                .background(
                                    LinearGradient(
                                        colors: [
                                            Color(red: 0xEF / 255.0, green: 0x3D / 255.0, blue: 0x46 / 255.0),
                                            Color(red: 0x38 / 255.0, green: 0x4E / 255.0, blue: 0xA2 / 255.0)
                                        ],
                                        startPoint: .leading,
                                        endPoint: .trailing
                                    )
                                )
                                .cornerRadius(15)
                                .shadow(color: .gray.opacity(0.3), radius: 5)
                        }

                        // Consultar nuevamente el aviso
                        Button {
                            mostrarAvisoPrivacidad = true
                        } label: {
                            Text("Aviso de privacidad")
                                .fontWeight(.semibold)
                                .foregroundColor(.blue)
                                .underline()
                        }
                    }
                    .padding(30)
                    .background(
                        RoundedRectangle(cornerRadius: 20)
                            .fill(Color.white)
                            .shadow(radius: 15)
                    )
                    .padding()

                    Image("efectopersona3")
                        .resizable()
                        .scaledToFit()
                        .frame(width: 200, height: 150)

                    HStack {
                        Spacer()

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

                        Spacer()
                    }
                }
            }
        }
        .sheet(isPresented: $mostrarAvisoPrivacidad) {
            AvisoPrivacidadView(
                esPrimeraVez: !avisoPrivacidadAceptado,
                alAceptar: {
                    avisoPrivacidadAceptado = true
                    mostrarAvisoPrivacidad = false
                },
                alCerrar: {
                    mostrarAvisoPrivacidad = false
                }
            )
            .interactiveDismissDisabled(!avisoPrivacidadAceptado)
        }
        .onAppear {
            if !avisoPrivacidadAceptado {
                mostrarAvisoPrivacidad = true
            } else {
                reproducirInstrucciones()
            }
        }
        .onChange(of: mostrarAvisoPrivacidad) { _, estaVisible in
            if !estaVisible && avisoPrivacidadAceptado {
                reproducirInstrucciones()
            }
        }
        .onChange(of: sonidoOrientativo) { _, nuevoValor in
            if nuevoValor {
                reproducirInstrucciones()
            } else {
                VozManager.shared.detener()
            }
        }
    }
}

#Preview {
    ContentView()
}
