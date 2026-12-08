/// Lo que los plugins pueden hacer con la biblioteca: consultarla y añadir libros.
/// La cumple el ViewModel, así que un plugin nunca depende de él directamente.
protocol BookLibrary: AnyObject {
    var books: [Book] { get }
    func addBook(title: String, author: String)
    func addBooks(_ books: [Book])
}
