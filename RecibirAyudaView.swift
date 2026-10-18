//
//  RecibirAyudaView.swift
//  caritaap2.0
//

import SwiftUI

struct RecibirAyudaView: View {
    @Environment(\.dismiss) var dismiss // Permite regresar atrás
    @State private var sonidoOrientativo = false
    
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
                
                VStack(spacing: 16) {
                    
                    HStack(spacing: 16) {
                        
                        // BOTÓN 1: SALUD
                        NavigationLink(destination: SaludView()) {
                            VStack {
                                ZStack {
                                    RoundedRectangle(cornerRadius: 20).fill(Color.pink)
                                        .frame(width: 130, height: 130)
                                    
                                    Image("salud")
                                        .renderingMode(.template)
                                        .resizable()
                                        .scaledToFit()
                                        .frame(width: 100, height: 100)
                                        .foregroundColor(.white)
                                }
                                Text("Salud")
                                    .fontWeight(.bold)
                                    .foregroundColor(.gray)
                            }
                            .padding()
                            .background(Color.white)
                            .cornerRadius(20)
                            .shadow(color: .gray.opacity(0.3), radius: 5)
                        }
                        
                        // BOTÓN 2: ALIMENTO
                        NavigationLink(destination: AlimentoView()) {
                            VStack {
                                ZStack {
                                    RoundedRectangle(cornerRadius: 20).fill(Color.orange)
                                        .frame(width: 130, height: 130)
                                    
                                    Image("alimento")
                                        .renderingMode(.template)
                                        .resizable()
                                        .scaledToFit()
                                        .frame(width: 100, height: 100)
                                        .foregroundColor(.white)
                                }
                                Text("Alimento")
                                    .fontWeight(.bold)
                                    .foregroundColor(.gray)
                            }
                            .padding()
                            .background(Color.white)
                            .cornerRadius(20)
                            .shadow(color: .gray.opacity(0.3), radius: 5)
                        }
                    }
                    
                    HStack(spacing: 16) {
                        
                        // BOTÓN 3: Comunidad
                        NavigationLink(destination: ComunidadView()) {
                            VStack {
                                ZStack {
                                    RoundedRectangle(cornerRadius: 20).fill(Color.blue)
                                        .frame(width: 130, height: 130)
                                    
                                    Image("comunidad")
                                        .renderingMode(.template)
                                        .resizable()
                                        .scaledToFit()
                                        .frame(width: 100, height: 100)
                                        .foregroundColor(.white)
                                }
                                Text("Comunidad")
                                    .fontWeight(.bold)
                                    .foregroundColor(.gray)
                            }
                            .padding()
                            .background(Color.white)
                            .cornerRadius(20)
                            .shadow(color: .gray.opacity(0.3), radius: 5)
                        }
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
                .padding(.bottom)
            }
        }
        .navigationBarBackButtonHidden(true)
    }
}

#Preview {
    RecibirAyudaView()
}
