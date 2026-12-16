//
//  ListaViewController.swift
//  Todofire
//
//  Pregunta 5: lista con Alamofire y fotos https con AlamofireImage.
//

import UIKit
import Alamofire
import AlamofireImage

/// Ítem de la lista. La URL de la foto se decodifica desde la clave "image".
private struct Item: Decodable {
    let name: String
    let image: String
}

final class ListaViewController: UIViewController {

    // MARK: - Outlets

    @IBOutlet weak var tableView: UITableView!

    // MARK: - Propiedades

    /// Mock propio de respaldo (mínimo 3 ítems con nombre y URL https).
    private let mockItems: [Item] = [
        Item(name: "Laptop", image: "https://promart.vteximg.com.br/arquivos/ids/10807858/imageUrl_1.jpg?v=639159481325400000"),
        Item(name: "Smartphone", image: "https://rimage.ripley.com.pe/home.ripley/Attachment/MKP/2165/PMP20000328989/full_image-1.png"),
        Item(name: "Memoria Ram", image: "https://http2.mlstatic.com/D_NQ_NP_2X_977464-MPE117773065907_092026-F.webp"),
        Item(name: "Audífonos", image: "https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcQl8PONZn39DGICDBMwj8koNd859eaAjM46dHobRfZa0wKzS8biohJMpsCQ&s=10")
    ]

    /// Mock propio publicado en https que devuelve un arreglo con las claves
    /// "name" e "image" (mínimo 3 ítems). El mock local de respaldo mantiene
    /// la pantalla funcional si no hay conexión.
    private let mockURL = "https://files.catbox.moe/3xx6dw.json"

    private var items: [Item] = []

    // MARK: - Lifecycle

    override func viewDidLoad() {
        super.viewDidLoad()
        title = "Lista"

        tableView.dataSource = self
        tableView.delegate = self
        tableView.rowHeight = 150

        // Se muestra de inmediato el mock propio y luego se intenta actualizar
        // con la petición AF.request al mock https.
        items = mockItems
        tableView.reloadData()

        cargarLista()
    }

    // MARK: - Alamofire

    private func cargarLista() {
        // La petición de la lista se realiza con AF.request.
        AF.request(mockURL)
            .validate()
            .responseDecodable(of: [Item].self) { [weak self] response in
                guard let self = self else { return }

                if case .success(let itemsRemotos) = response.result, !itemsRemotos.isEmpty {
                    self.items = itemsRemotos
                    self.tableView.reloadData()
                }
            }
    }
}

// MARK: - UITableViewDataSource / UITableViewDelegate

extension ListaViewController: UITableViewDataSource, UITableViewDelegate {

    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        items.count
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        guard let cell = tableView.dequeueReusableCell(
            withIdentifier: "MyTableViewCell",
            for: indexPath
        ) as? MyTableViewCell else {
            return UITableViewCell()
        }

        let item = items[indexPath.row]
        cell.myLabel.text = item.name

        if let url = URL(string: item.image), url.scheme == "https" {
            // La foto se carga con af.setImage(withURL:).
            cell.myImage.af.setImage(
                withURL: url,
                placeholderImage: UIImage(systemName: "photo")
            )
        } else {
            cell.myImage.image = UIImage(systemName: "photo")
        }

        return cell
    }

    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        150
    }

    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)
    }
}
