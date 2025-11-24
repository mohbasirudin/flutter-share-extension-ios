import UIKit
import MobileCoreServices
import UniformTypeIdentifiers

class ShareViewController: UIViewController {

    override func viewDidLoad() {
        super.viewDidLoad()
        handleSharedFiles()
    }

    func handleSharedFiles() {
        guard let inputItems = extensionContext?.inputItems as? [NSExtensionItem] else {
            closeExtension()
            return
        }

        let supportedTypes: [UTType] = [.image, .video, .data, .item]
        var savedFiles: [String] = []

        let dispatchGroup = DispatchGroup()

        for item in inputItems {
            guard let attachments = item.attachments else { continue }

            for provider in attachments {
                for type in supportedTypes {
                    if provider.hasItemConformingToTypeIdentifier(type.identifier) {

                        dispatchGroup.enter()

                        provider.loadFileRepresentation(forTypeIdentifier: type.identifier) { tempURL, error in
                            if let tempURL = tempURL {
                                if let finalPath = self.saveToAppGroup(tempURL: tempURL) {
                                    savedFiles.append(finalPath)
                                }
                            } else {
                                print("Error:", error?.localizedDescription ?? "unknown")
                            }
                            dispatchGroup.leave()
                        }

                        break
                    }
                }
            }
        }

        dispatchGroup.notify(queue: .main) {
            // Save array to shared UserDefaults
            let defaults = UserDefaults(suiteName: "group.id.bee.appshare")
            defaults?.set(savedFiles, forKey: "shared_files")
            defaults?.synchronize()

            self.openMainApp()
            self.closeExtension()
        }
    }

    func saveToAppGroup(tempURL: URL) -> String? {
        guard let container = FileManager.default.containerURL(
            forSecurityApplicationGroupIdentifier: "group.id.bee.appshare"
        ) else { return nil }

        let destURL = container.appendingPathComponent(tempURL.lastPathComponent)

        do {
            if FileManager.default.fileExists(atPath: destURL.path) {
                try FileManager.default.removeItem(at: destURL)
            }
            try FileManager.default.copyItem(at: tempURL, to: destURL)

            return destURL.path

        } catch {
            print("Copy error:", error.localizedDescription)
            return nil
        }
    }

    func openMainApp() {
        guard let url = URL(string: "appshare://share") else { return }

        var responder: UIResponder? = self
        while responder != nil {
            if let app = responder as? UIApplication {
                app.open(url, options: [:], completionHandler: nil)
                break
            }
            responder = responder?.next
        }
    }

    func closeExtension() {
        extensionContext?.completeRequest(returningItems: nil, completionHandler: nil)
    }
}
