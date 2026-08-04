import Foundation

final class PythonEngine {

    static let shared = PythonEngine()

    private init() {}

    /// Whether at least one round's HTML has ever been downloaded via
    /// `sync`. Several commands (`rounds`, `performance`, `performance-index`,
    /// `insight`, `insights`, `round-detail`) re-parse a round's saved HTML
    /// on every call rather than reading pre-computed data, so on a fresh
    /// install — or a fresh Debug build, whose bundled `Resources` don't
    /// carry over any previously-downloaded HTML — those calls fail
    /// outright with a `FileNotFoundError` until a sync has actually run.
    ///
    /// This is a plain filesystem check, not a Python call: it just looks
    /// at whether `data/html` (a sibling of `bridge.py` in the bundle,
    /// matching `BASE_DIR` in `bridge.py` itself) has anything in it.
    var hasDownloadedRounds: Bool {

        guard let bridgeURL = Bundle.main.url(
            forResource: "bridge",
            withExtension: "py"
        ) else {
            return false
        }

        let htmlFolder = bridgeURL
            .deletingLastPathComponent()
            .appendingPathComponent("data/html")

        guard let contents = try? FileManager.default.contentsOfDirectory(
            at: htmlFolder,
            includingPropertiesForKeys: nil
        ) else {
            return false
        }

        return contents.contains {
            $0.pathExtension.lowercased() == "html"
        }

    }

    /// Splits a command string into arguments, treating a double-quoted
    /// phrase as a single argument even if it contains spaces — e.g.
    /// `sync "a@b.com" "some pass"` → ["sync", "a@b.com", "some pass"].
    ///
    /// The previous version split on every space first and only *then*
    /// stripped quote characters, which meant quoting never actually did
    /// anything for a value containing a space — it just silently split
    /// into multiple arguments anyway. That happened to be harmless for
    /// email/password (rarely have spaces), but a real problem once a
    /// command needs a genuinely multi-word value, like a course name
    /// ("Nieuwegeinse Golfclub zonder hazards") or a free-text note.
    private static func tokenize(_ command: String) -> [String] {

        var tokens: [String] = []
        var current = ""
        var insideQuotes = false

        for character in command {

            if character == "\"" {

                insideQuotes.toggle()

                continue

            }

            if character == " " && !insideQuotes {

                if !current.isEmpty {

                    tokens.append(current)

                    current = ""

                }

                continue

            }

            current.append(character)

        }

        if !current.isEmpty {

            tokens.append(current)

        }

        return tokens

    }

    @discardableResult
    func execute(command: String) throws -> Data {

        let process = Process()
        let outputPipe = Pipe()
        let errorPipe = Pipe()

        process.executableURL = URL(fileURLWithPath: "/usr/bin/python3")

        guard let bridgeURL = Bundle.main.url(
            forResource: "bridge",
            withExtension: "py"
        ) else {
            throw PythonError.pythonFailed(
                "bridge.py not found in app bundle."
            )
        }

        let arguments = Self.tokenize(command)

        process.arguments = [bridgeURL.path] + arguments

        process.standardOutput = outputPipe
        process.standardError = errorPipe

        // ---------------------------------------------------------
        // Environment
        // ---------------------------------------------------------

        var environment = ProcessInfo.processInfo.environment

        if let apiKey = KeychainService.shared.loadAPIKey() {

            environment["OPENAI_API_KEY"] = apiKey

        } else {

            print("WARNING: no OpenAI API key saved — set one in Settings.")

        }

        process.environment = environment

        // ---------------------------------------------------------
        // Debug
        // ---------------------------------------------------------

        print("----------------------------------------")
        print("PYTHON EXECUTION")
        print("----------------------------------------")
        print("Executable :", process.executableURL?.path ?? "")
        print("Arguments  :", process.arguments ?? [])
        print("----------------------------------------")

        do {
            try process.run()
        } catch {
            throw PythonError.pythonFailed(
                "Unable to start Python: \(error.localizedDescription)"
            )
        }

        process.waitUntilExit()

        let stdout = outputPipe.fileHandleForReading.readDataToEndOfFile()
        let stderr = errorPipe.fileHandleForReading.readDataToEndOfFile()

        let stdoutText = String(data: stdout, encoding: .utf8) ?? ""
        let stderrText = String(data: stderr, encoding: .utf8) ?? ""

        print("Exit Code:", process.terminationStatus)

        if !stdoutText.isEmpty {
            print("STDOUT")
            print(stdoutText)
        }

        if !stderrText.isEmpty {
            print("STDERR")
            print(stderrText)
        }

        guard process.terminationStatus == 0 else {
            throw PythonError.pythonFailed(
                stderrText.isEmpty
                    ? "Python exited with code \(process.terminationStatus)"
                    : stderrText
            )
        }

        guard !stdout.isEmpty else {
            throw PythonError.pythonFailed(
                "Python returned no output."
            )
        }

        return stdout
    }
}

enum PythonError: LocalizedError {

    case pythonFailed(String)

    var errorDescription: String? {
        switch self {
        case .pythonFailed(let message):
            return message
        }
    }
}

