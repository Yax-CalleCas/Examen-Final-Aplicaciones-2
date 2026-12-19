import UIKit
import FirebaseAuth

final class LoginViewController: UIViewController {

    @IBOutlet weak var txtCorreo: UITextField!
    @IBOutlet weak var txtPassword: UITextField!
    @IBOutlet weak var btnIngresar: UIButton!

    override func viewDidLoad() {
        super.viewDidLoad()
        configurarUI()
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)

        navigationController?.setNavigationBarHidden(true, animated: animated)

        txtCorreo.text = UserDefaults.standard.string(forKey: "kUsuario")
    }

    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        navigationController?.setNavigationBarHidden(false, animated: animated)
    }

    private func configurarUI() {
        txtCorreo.delegate = self
        txtPassword.delegate = self

        btnIngresar.layer.cornerRadius = 10
        btnIngresar.backgroundColor = .systemOrange
        btnIngresar.setTitleColor(.white, for: .normal)
        btnIngresar.titleLabel?.font = .boldSystemFont(ofSize: 17)

        let tap = UITapGestureRecognizer(target: self, action: #selector(ocultarTeclado))
        tap.cancelsTouchesInView = false
        view.addGestureRecognizer(tap)
    }

    @objc private func ocultarTeclado() {
        view.endEditing(true)
    }

    @IBAction func ingresarTapped(_ sender: UIButton) {
        view.endEditing(true)

        guard let correo = txtCorreo.text?.trimmingCharacters(in: .whitespacesAndNewlines),
              !correo.isEmpty,
              let password = txtPassword.text,
              !password.isEmpty else {
            mostrarError("Ingrese el correo y la contraseña.")
            return
        }

        btnIngresar.isEnabled = false
        btnIngresar.alpha = 0.6

        Auth.auth().signIn(withEmail: correo, password: password) { [weak self] _, error in
            guard let self = self else { return }

            guard let error = error as NSError? else {
                self.iniciarSesionExitosa(email: correo)
                return
            }

            if error.code == AuthErrorCode.userNotFound.rawValue ||
                error.code == AuthErrorCode.invalidCredential.rawValue {
                self.crearCuenta(email: correo, password: password)
            } else {
                self.mostrarError(error.localizedDescription)
            }
        }
    }

    private func crearCuenta(email: String, password: String) {
        Auth.auth().createUser(withEmail: email, password: password) { [weak self] _, error in
            guard let self = self else { return }

            if let error = error {
                self.mostrarError(error.localizedDescription)
                return
            }

            self.iniciarSesionExitosa(email: email)
        }
    }

    private func iniciarSesionExitosa(email: String) {
        // Solo se guarda el correo, nunca la contraseña.
        UserDefaults.standard.set(email, forKey: "kUsuario")
        txtPassword.text = nil
        btnIngresar.isEnabled = true
        btnIngresar.alpha = 1

        let storyboard = UIStoryboard(name: "Main", bundle: nil)
        guard let home = storyboard.instantiateViewController(
            withIdentifier: "HomeViewController"
        ) as? HomeViewController else { return }

        navigationController?.pushViewController(home, animated: true)
    }

    private func mostrarError(_ mensaje: String) {
        btnIngresar.isEnabled = true
        btnIngresar.alpha = 1

        let alerta = UIAlertController(
            title: "Error al iniciar sesión",
            message: mensaje,
            preferredStyle: .alert
        )
        alerta.addAction(UIAlertAction(title: "Aceptar", style: .default))
        present(alerta, animated: true)
    }
}

extension LoginViewController: UITextFieldDelegate {

    func textFieldShouldReturn(_ textField: UITextField) -> Bool {
        if textField == txtCorreo {
            txtPassword.becomeFirstResponder()
        } else {
            textField.resignFirstResponder()
            ingresarTapped(btnIngresar)
        }
        return true
    }
}
