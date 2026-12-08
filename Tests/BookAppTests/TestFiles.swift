import Foundation

/// Borra un fichero de prueba de la carpeta Documentos.
func removeFromDocuments(_ filename: String) {
    let documents = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first!
    try? FileManager.default.removeItem(at: documents.appendingPathComponent(filename))
}
