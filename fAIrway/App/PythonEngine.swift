import Foundation


final class PythonEngine {


    static let shared = PythonEngine()


    private init() {}



    func execute(
        command: String
    ) throws -> Data {

        let process = Process()

        let outputPipe = Pipe()

        let errorPipe = Pipe()


        let pythonURL = URL(
            fileURLWithPath:
                "/usr/bin/python3"
        )


        guard let bridgeURL = Bundle.main.url(
            forResource: "bridge",
            withExtension: "py"
        ) else {

            throw NSError(
                domain: "fAIrway",
                code: 1,
                userInfo: [
                    NSLocalizedDescriptionKey:
                        "bridge.py not found in app bundle"
                ]
            )
        }


        let arguments = command
            .split(separator: " ")
            .map {
                $0
                    .trimmingCharacters(
                        in: CharacterSet(charactersIn: "\"")
                    )
            }

        process.executableURL = pythonURL


        process.arguments =
            [
                bridgeURL.path
            ] + arguments



        process.standardOutput =
            outputPipe


        process.standardError =
            errorPipe



        print(
            "PYTHON COMMAND:",
            pythonURL.path,
            process.arguments ?? []
        )



        do {

            try process.run()

        } catch {

            print(
                "PYTHON START ERROR:",
                error
            )


            throw PythonError.pythonFailed(
                error.localizedDescription
            )

        }



        process.waitUntilExit()



        let output =
            outputPipe
                .fileHandleForReading
                .readDataToEndOfFile()



        let errorOutput =
            errorPipe
                .fileHandleForReading
                .readDataToEndOfFile()



        let outputText =
            String(
                data: output,
                encoding: .utf8
            )
            ?? ""



        let errorText =
            String(
                data: errorOutput,
                encoding: .utf8
            )
            ?? ""



        print(
            "PYTHON EXIT:",
            process.terminationStatus
        )


        if !outputText.isEmpty {

            print(
                "PYTHON OUTPUT:",
                outputText
            )

        }


        if !errorText.isEmpty {

            print(
                "PYTHON ERROR:",
                errorText
            )

        }



        guard process.terminationStatus == 0 else {

            throw PythonError.pythonFailed(
                errorText.isEmpty
                    ? "Python exited with code \(process.terminationStatus)"
                    : errorText
            )

        }



        guard !output.isEmpty else {

            throw PythonError.pythonFailed(
                "Python returned no output"
            )

        }



        return output

    }

}



enum PythonError: Error {


    case pythonFailed(
        String
    )

}
