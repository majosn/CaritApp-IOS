//
//  AvisoPrivacidadView.swift
//  caritaap2.0
//
//  Created by Rafael Veana Hernández on 29/11/26.
//



import SwiftUI

struct AvisoPrivacidadView: View {

    let esPrimeraVez: Bool
    let alAceptar: () -> Void
    let alCerrar: () -> Void

    private let avisoPrivacidad = """
    En CaritApp, aplicación desarrollada para facilitar el acceso a los servicios de Cáritas Puebla, nos comprometemos a respetar y proteger la privacidad de todas las personas que utilizan nuestra aplicación.

    La información personal que proporciones, como tu nombre, edad, CURP, datos de contacto y cualquier otro dato solicitado en los formularios, será utilizada únicamente para atender tus solicitudes de apoyo, facilitar la comunicación y dar seguimiento a los servicios que ofrece la fundación.

    En caso de utilizar funciones de ubicación, esta podrá emplearse para mostrarte parroquias y servicios cercanos. Asimismo, algunos formularios permiten compartir información mediante WhatsApp, por lo que tú decides si deseas enviar los datos preparados por la aplicación.

    Nos comprometemos a procurar el manejo responsable y confidencial de la información, evitando su uso para fines distintos a los relacionados con los servicios de Cáritas Puebla.

    Como usuario, tienes derecho a solicitar información sobre el uso de tus datos personales, así como pedir su acceso, rectificación, cancelación u oponerte a su tratamiento, conforme a la legislación aplicable.

    En Cáritas Puebla creemos que ayudar también significa respetar la dignidad y privacidad de cada persona.

    Gracias por confiar en nosotros y utilizar CaritApp.
    """

    var body: some View {
        ZStack {
            Color(.systemGray6)
                .ignoresSafeArea()

            VStack(spacing: 20) {
                Image(systemName: "hand.raised.fill")
                    .font(.system(size: 45))
                    .foregroundColor(.blue)
                    .padding(.top, 20)

                Text("Aviso de privacidad")
                    .font(.title2)
                    .fontWeight(.bold)
                    .multilineTextAlignment(.center)

                ScrollView {
                    Text(avisoPrivacidad)
                        .font(.body)
                        .foregroundColor(.primary)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding()
                }
                .frame(maxWidth: .infinity)
                .background(Color.white)
                .cornerRadius(15)

                Button(action: {
                    if esPrimeraVez {
                        alAceptar()
                    } else {
                        alCerrar()
                    }
                }) {
                    Text(esPrimeraVez ? "Aceptar y continuar" : "Cerrar")
                        .fontWeight(.bold)
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color.blue)
                        .cornerRadius(15)
                }
            }
            .padding(25)
        }
    }
}

#Preview {
    AvisoPrivacidadView(
        esPrimeraVez: true,
        alAceptar: {},
        alCerrar: {}
    )
}
