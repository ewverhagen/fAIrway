import Foundation

final class PythonEngine {

    static let shared = PythonEngine()

    private init() {}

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

        let arguments = command
            .split(separator: " ")
            .map {
                $0.trimmingCharacters(
                    in: CharacterSet(charactersIn: "\"")
                )
            }

        process.arguments = [bridgeURL.path] + arguments

        process.standardOutput = outputPipe
        process.standardError = errorPipe

        // ---------------------------------------------------------
        // Environment
        // ---------------------------------------------------------

        var environment = ProcessInfo.processInfo.environment

        let configURL = FileManager.default.homeDirectoryForCurrentUser
            .appendingPathComponent(".fairway.json")

        if
            let data = try? Data(contentsOf: configURL),
            let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
            let apiKey = json["openai_api_key"] as? String
        {
            environment["OPENAI_API_KEY"] = apiKey
        } else {
            print("WARNING: ~/.fairway.json not found or missing openai_api_key")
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
