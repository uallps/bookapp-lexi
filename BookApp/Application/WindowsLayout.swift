import SwiftUI

// En Windows, SwiftOpenUI construye las vistas con estado propio (`@State`, un plugin o un
// objeto del entorno) después de repartir el espacio a las que las contienen: dentro de una
// lista o un formulario se quedan con altura 0, y una pantalla, con el tamaño de su contenido.
// Estos dos ajustes lo evitan. En Mac y Linux no cambian nada.

extension View {
    /// Para una sección o fila que guarda un plugin: se construye junto con la vista que la contiene.
    /// Solo sirve para vistas sin `@State` ni `@Environment`.
    func inlinedOnWindows() -> some View {
#if os(Windows)
        body
#else
        self
#endif
    }

    /// Para el contenido de una pantalla: ocupa todo el espacio que le da la ventana.
    func fillsScreenOnWindows() -> some View {
#if os(Windows)
        // Sin tamaño propio, la pantalla conserva el que ya le ha dado la ventana.
        frame(width: 0, height: 0, alignment: .topLeading)
#else
        self
#endif
    }
}
