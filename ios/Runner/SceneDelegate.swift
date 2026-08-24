import Flutter
import UIKit

class SceneDelegate: FlutterSceneDelegate {
  override func scene(
    _ scene: UIScene,
    willConnectTo session: UISceneSession,
    options connectionOptions: UIScene.ConnectionOptions
  ) {
    super.scene(scene, willConnectTo: session, options: connectionOptions)
    let appDelegate = UIApplication.shared.delegate as? AppDelegate
    for context in connectionOptions.urlContexts {
      appDelegate?.enqueueIncomingFile(context.url)
    }
  }

  override func scene(
    _ scene: UIScene,
    openURLContexts URLContexts: Set<UIOpenURLContext>
  ) {
    super.scene(scene, openURLContexts: URLContexts)
    let appDelegate = UIApplication.shared.delegate as? AppDelegate
    for context in URLContexts {
      appDelegate?.enqueueIncomingFile(context.url)
    }
  }

}
