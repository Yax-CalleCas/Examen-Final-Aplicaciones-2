import UIKit
import FirebaseAuth
import FirebaseFirestore

final class HomeViewController: UIViewController {

    @IBOutlet weak var txtDireccion: UITextField!
    @IBOutlet weak var txtTelefono: UITextField!
    @IBOutlet weak var btnGuardar: UIButton!
    @IBOutlet weak var btnEliminar: UIButton!
    @IBOutlet weak var btnLista: UIButton!
    @IBOutlet weak var btnCerrarSesion: UIButton!

    private let db = Firestore.firestore()

    override func viewDidLoad() {
        super.viewDidLoad()
        title = "Home"
        navigationItem.hidesBackButton = true
        configurarUI()
    }

    private func configurarUI() {
        btnGuardar.layer.cornerRadius = 10
        btnGuardar.backgroundColor = .systemOrange
        btnGuardar.setTitleColor(.white, for: .normal)
        btnGuardar.titleLabel?.font = .boldSystemFont(ofSize: 17)

        btnLista.layer.cornerRadius = 10
        btnLista.backgroundColor = .systemBlue
        btnLista.setTitleColor(.white, for: .normal)

        btnEliminar.layer.cornerRadius = 10
        btnEliminar.setTitleColor(.systemRed, for: .normal)

        btnCerrarSesion.layer.cornerRadius = 10
        btnCerrarSesion.setTitleColor(.systemGray, for: .normal)
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        recargar()
    }

    @IBAction func guardarTapped(_ sender: UIButton) {
        view.endEditing(true)

        guard let email = Auth.auth().currentUser?.email else {
            mostrarAlerta(
                titulo: "Sesión no válida",
                mensaje: "No hay un usuario autenticado. Vuelva a iniciar sesión."
            )
            return
        }

        let address = txtDireccion.text?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        let phone = txtTelefono.text?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""

        // El identificador del documento es el correo del usuario.
        db.collection("users").document(email).setData([
            "provider": "email",
            "address": address,
            "phone": phone
        ]) { [weak self] error in
            guard let self = self else { return }

            if let error = error {
                self.mostrarAlerta(titulo: "Error al guardar", mensaje: error.localizedDescription)
            } else {
                self.mostrarAlerta(
                    titulo: "Todofire",
                    mensaje: "Datos guardados correctamente en Firestore."
                )
            }
        }
    }

    @IBAction func eliminarTapped(_ sender: UIButton) {
        guard let email = Auth.auth().currentUser?.email else {
            mostrarAlerta(
                titulo: "Sesión no válida",
                mensaje: "No hay un usuario autenticado. Vuelva a iniciar sesión."
            )
            return
        }

        db.collection("users").document(email).delete { [weak self] error in
            guard let self = self else { return }

            if let error = error {
                self.mostrarAlerta(titulo: "Error al eliminar", mensaje: error.localizedDescription)
                return
            }

            self.txtDireccion.text = ""
            self.txtTelefono.text = ""
            self.recargar()
        }
    }

    @IBAction func listaTapped(_ sender: UIButton) {
        let storyboard = UIStoryboard(name: "Main", bundle: nil)
        guard let lista = storyboard.instantiateViewController(
            withIdentifier: "ListaViewController"
        ) as? ListaViewController else { return }

        navigationController?.pushViewController(lista, animated: true)
    }

    @IBAction func cerrarSesionTapped(_ sender: UIButton) {
        do {
            try Auth.auth().signOut()
            UserDefaults.standard.removeObject(forKey: "kUsuario")
            navigationController?.popToRootViewController(animated: true)
        } catch {
            mostrarAlerta(titulo: "Error al cerrar sesión", mensaje: error.localizedDescription)
        }
    }

    func recargar() {
        guard let email = Auth.auth().currentUser?.email else { return }

        db.collection("users").document(email).getDocument { [weak self] snapshot, error in
            guard let self = self else { return }

            if let error = error {
                print("Error al leer Firestore: \(error.localizedDescription)")
                return
            }

            guard let data = snapshot?.data() else { return }

            self.txtDireccion.text = data["address"] as? String ?? ""
            self.txtTelefono.text = data["phone"] as? String ?? ""
        }
    }

    private func mostrarAlerta(titulo: String, mensaje: String) {
        let alerta = UIAlertController(title: titulo, message: mensaje, preferredStyle: .alert)
        alerta.addAction(UIAlertAction(title: "Aceptar", style: .default))
        present(alerta, animated: true)
    }
}
