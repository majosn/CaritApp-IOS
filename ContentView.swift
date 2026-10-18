//
//  ContentView.swift
//  caritaap2.0
//
//  Created by Alumno on 01/10/26.
//

import SwiftUI

struct ContentView: View {
    @State private var sonidoOrientativo = false
    
    var body: some View {
        NavigationStack {
            ZStack {
                Color(.systemGray6).ignoresSafeArea() // 🎨 COLOR DE FONDO PANTALLA
                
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
                                        Color(red: 0xEF / 255.0, green: 0x3D / 255.0, blue: 0x46 / 255.0), // Rojo (#EF3D46)
                                        Color(red: 0x38 / 255.0, green: 0x4E / 255.0, blue: 0xA2 / 255.0)  // Azul (#384EA2)
                                    ],
                                    startPoint: .leading,
                                    endPoint: .trailing
                                )
                            )
                                .cornerRadius(15)
                                .shadow(color: .gray.opacity(0.3), radius: 5)
                        }
                    }
                    .padding(30)
                    .background(RoundedRectangle(cornerRadius: 20).fill(Color.white).shadow(radius: 15))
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
    }
}


#Preview {
    ContentView()
}

