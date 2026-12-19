import UIKit
import Alamofire
import AlamofireImage

private struct Item: Decodable {
    let name: String
    let image: String
}

final class ListaViewController: UIViewController {

    @IBOutlet weak var tableView: UITableView!

    private let mockItems: [Item] = [
        Item(name: "Laptop", image: "https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcSO88yac0OZRaMOxX7Y4kVVqPLowzU3SlfDfDAiz-ww6Q&s=10"),
        Item(name: "Smartphone", image: "https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcRgrxxuP7Auemt5NmpEsqLic4UJrcn9D_XRK9WjGfpHyQ&s=10"),
        Item(name: "Cargador iphone", image: "https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcQtfc_c-jS3uOqBxF_U3QnyZXSmdphNXqLQjxqa7up6LA&s=10"),
        Item(name: "Audífonos", image: "https://www.jbl.com.pe/dw/image/v2/BFND_PRD/on/demandware.static/-/Sites-masterCatalog_Harman/default/dw15a047b5/01.LS_JBL_Tune_680NC_Product_Image_Hero_Blue.png?sw=535&sh=535")
    ]

    private let mockURL = "https://files.catbox.moe/qx1ev0.json"
    private var items: [Item] = []

    override func viewDidLoad() {
        super.viewDidLoad()
        title = "Lista"

        tableView.dataSource = self
        tableView.delegate = self
        tableView.rowHeight = 150

        items = mockItems
        tableView.reloadData()

        cargarLista()
    }

    private func cargarLista() {
        guard let url = URL(string: mockURL) else { return }

        // Evita usar una copia cacheada del JSON.
        var request = URLRequest(
            url: url,
            cachePolicy: .reloadIgnoringLocalCacheData,
            timeoutInterval: 30
        )
        request.setValue("no-cache", forHTTPHeaderField: "Cache-Control")

        AF.request(request)
            .validate()
            .responseDecodable(of: [Item].self) { [weak self] response in
                guard let self = self else { return }

                switch response.result {
                case .success(let itemsRemotos) where !itemsRemotos.isEmpty:
                    self.items = itemsRemotos
                    ImageDownloader.default.imageCache?.removeAllImages()
                    self.tableView.reloadData()
                case .success:
                    print("Lista remota vacía; se mantiene el mock local.")
                case .failure(let error):
                    print("No se pudo cargar la lista remota: \(error.localizedDescription)")
                }
            }
    }
}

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

        // Cancela la descarga previa de la celda reciclada.
        cell.myImage.af.cancelImageRequest()
        cell.myImage.image = UIImage(systemName: "photo")

        if let components = URLComponents(string: item.image), components.scheme == "https" {
            if let url = components.url {
                let imageRequest = URLRequest(
                    url: url,
                    cachePolicy: .useProtocolCachePolicy,
                    timeoutInterval: 30
                )
                cell.myImage.af.setImage(
                    withURLRequest: imageRequest,
                    placeholderImage: UIImage(systemName: "photo"),
                    imageTransition: .crossDissolve(0.2)
                )
            }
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

