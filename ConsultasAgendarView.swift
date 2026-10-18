//
//  ConsultasAgendarView.swift
//  caritaap2.0
//
//  Created by Alumno on 07/10/26.
//


import SwiftUI

struct ConsultasAgendarView: View {
    // ✏️ VARIABLES DE LOS CAMPOS
    @State private var nombre = ""
    @State private var curp = ""
    @State private var edad = ""
    @Environment(\.dismiss) var dismiss
    
    //pa mandar por whasa

    func enviarWhatsApp() {
        let numeroTelefono = "522225640303"
        let mensaje = "Agendar cita, nombre: \(nombre), Curp \(curp), edad: \(edad)"
        
        guard let mensajeCodificado = mensaje.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed),
              let url = URL(string: "https://wa.me/\(numeroTelefono)?text=\(mensajeCodificado)") else {
            return
        }
        
        UIApplication.shared.open(url)
    }
    
    var body: some View {
        ZStack {
            Color(.systemGray6).ignoresSafeArea()
            
            VStack(spacing: 15) {
                Text("Agendar")
                    .font(.title)
                    .fontWeight(.bold)
                    .foregroundColor(.white)
                    .frame(width: 330, height: 70)
                    .background(RoundedRectangle(cornerRadius: 20).fill(Color.indigo))
                    .shadow(color: .gray.opacity(0.3), radius: 5, x: 0, y: 3)
                    .padding(.top, 8)
                VStack(alignment: .leading, spacing: 20) {
                    Text("Nombre completo:")
                        .fontWeight(.semibold)
                    
                    TextField("", text: $nombre)
                        .padding()
                        .background(Color(.systemGray5))
                        .cornerRadius(10)
                        
                    
                    Text("CURP:")
                        .fontWeight(.semibold)
                    
                    TextField("", text: $curp)
                        .keyboardType(.decimalPad)
                        .padding()
                        .background(Color(.systemGray5))
                        .cornerRadius(10)
                    
                    
                    Text("Edad:")
                        .fontWeight(.semibold)
                    
                    TextField("", text: $edad)
                        .keyboardType(.decimalPad)
                        .padding()
                        .background(Color(.systemGray5))
                        .cornerRadius(10)
                    
                    Spacer()
                    
                    
                    Button(action: {
                        enviarWhatsApp()
                    }) {
                        Text("Enviar")
                            .fontWeight(.bold)
                            .foregroundColor(.black)
                            .padding()
                            .frame(maxWidth: .infinity)
                            .background(Capsule().fill(Color(.systemGray5)))
                            .shadow(color: .gray.opacity(0.3), radius: 5)
                    }
                }
                .padding()
                .background(RoundedRectangle(cornerRadius: 20).fill(Color.white))
                .padding(.horizontal)
                
                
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
                        .shadow(radius: 15)
                    }
                }
            }
        }
        .navigationBarBackButtonHidden(true)
    }
}


#Preview {
    ConsultasAgendarView()
}

