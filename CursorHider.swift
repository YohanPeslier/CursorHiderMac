import Foundation
import CoreGraphics

// ----------------------------------------------------
// API privée macOS permettant d'agir sur le curseur
// même lorsque l'application est en arrière-plan.
// ----------------------------------------------------

typealias CGSConnectionID = UInt32

@_silgen_name("CGSMainConnectionID")
func CGSMainConnectionID() -> CGSConnectionID

@_silgen_name("CGSSetConnectionProperty")
func CGSSetConnectionProperty(
    _ connection: CGSConnectionID,
    _ targetConnection: CGSConnectionID,
    _ key: CFString,
    _ value: CFTypeRef
) -> CGError


// ----------------------------------------------------
// Réglages
// ----------------------------------------------------

let hideDelay: TimeInterval = 2.0
let checkInterval: TimeInterval = 0.05

let display = CGMainDisplayID()

var lastPosition = CGEvent(source: nil)?.location ?? .zero
var lastMovement = Date()
var cursorHidden = false


// ----------------------------------------------------
// Autoriser le contrôle du curseur en arrière-plan
// ----------------------------------------------------

let connection = CGSMainConnectionID()

let result = CGSSetConnectionProperty(
    connection,
    connection,
    "SetsCursorInBackground" as CFString,
    kCFBooleanTrue
)

print("CursorHider démarré")
print("Masquage après \(hideDelay) secondes.")
print("CGS result :", result)
print("Ctrl+C pour quitter.")


// ----------------------------------------------------
// Fermeture propre avec Ctrl+C
// ----------------------------------------------------

signal(SIGINT, SIG_IGN)

let signalSource = DispatchSource.makeSignalSource(
    signal: SIGINT,
    queue: .main
)

signalSource.setEventHandler {

    if cursorHidden {
        CGDisplayShowCursor(display)
    }

    print("\nCursorHider arrêté.")
    exit(0)
}

signalSource.resume()


// ----------------------------------------------------
// Surveillance de la souris
// ----------------------------------------------------

Timer.scheduledTimer(withTimeInterval: checkInterval, repeats: true) { _ in

    guard let event = CGEvent(source: nil) else {
        return
    }

    let currentPosition = event.location

    // La souris / le trackpad vient de bouger
    if currentPosition != lastPosition {

        lastPosition = currentPosition
        lastMovement = Date()

        if cursorHidden {

            CGDisplayShowCursor(display)
            cursorHidden = false

            print("🖱️ Curseur visible")
        }
    }

    // Souris immobile suffisamment longtemps
    else if !cursorHidden &&
            Date().timeIntervalSince(lastMovement) >= hideDelay {

        let result = CGDisplayHideCursor(display)

        if result == .success {
            cursorHidden = true
            print("💨 Curseur masqué")
        }
    }
}


// ----------------------------------------------------
// Boucle principale
// ----------------------------------------------------

RunLoop.main.run()
