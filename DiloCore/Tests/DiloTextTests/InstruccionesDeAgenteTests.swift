import Foundation
import Testing

/// `AGENTS.md` es la única fuente de instrucciones del proyecto y `CLAUDE.md`
/// contiene solo `@AGENTS.md`. Este test es la guardia: falla si `CLAUDE.md`
/// vuelve a llevar contenido o si `AGENTS.md` queda vacío o como puntero.
/// Equivale a `tests/unit/agentInstructions.test.ts` del repo Tauri, en Swift.
struct InstruccionesDeAgenteTests {
  /// `DiloCore/Tests/DiloTextTests/<archivo>` → la raíz del repo.
  static let raiz = URL(fileURLWithPath: #filePath)
    .deletingLastPathComponent()
    .deletingLastPathComponent()
    .deletingLastPathComponent()
    .deletingLastPathComponent()

  static func leer(_ nombre: String) throws -> String {
    try String(contentsOf: raiz.appending(path: nombre), encoding: .utf8)
  }

  @Test func claudeApuntaAAgents() throws {
    let claude = try Self.leer("CLAUDE.md")
    #expect(
      claude.trimmingCharacters(in: .whitespacesAndNewlines) == "@AGENTS.md",
      "CLAUDE.md debe ser solo @AGENTS.md: el contenido va en AGENTS.md"
    )
  }

  @Test func agentsTieneElContenido() throws {
    let agents = try Self.leer("AGENTS.md")
    #expect(agents.split(separator: "\n").count > 10, "AGENTS.md quedó demasiado corto")
    #expect(!agents.hasPrefix("@"), "AGENTS.md es un puntero, no el contenido")
  }
}
