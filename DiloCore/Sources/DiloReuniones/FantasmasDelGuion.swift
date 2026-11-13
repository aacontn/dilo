import Foundation

/// Lo que Parakeet escribe sobre un silencio o un ruido de la pista y nadie
/// dijo: un «Mm-hmm.» de siete segundos, un «Yeah.», un «But they're none.»
/// en una conversación en español, una sílaba en bucle dentro de una sola
/// palabra. En la reunión del 2026-11-02 eran unas veinte frases, y cada una
/// partía en dos la intervención del otro.
///
/// No se borran: siguen en `guion.jsonl`. Sólo no entran al guion que se lee
/// (`LineasDelGuion.armar`). Las reglas miran texto y nada más, sin medir
/// todavía con más reuniones: lo de fondo es no transcribir los silencios.
public enum FantasmasDelGuion {
  /// Una frase más larga que esto no se toca: una oración entera en inglés
  /// la dijo alguien. Seis y no cuatro por «Yeah, I don't know what I'm».
  public static let palabrasMaximas = 6
  /// Las vueltas de una sílaba dentro de una palabra («pa-pa-pa-pa») que ya
  /// no son habla.
  public static let vueltasDeSilaba = 4

  /// Sonidos de quien escucha, sin palabra adentro. «Sí», «ya» y «claro» no
  /// están: pueden ser la respuesta a una pregunta.
  static let sonidos: Set<String> = ["mm", "mmm", "mhm", "mmhmm", "hm", "hmm", "uhhuh", "huh", "uh", "um"]

  /// Palabras de función del inglés y el francés que no existen en español.
  /// Marcan una frase corta como inventada; un nombre propio o un término
  /// técnico («CRM», «Gmail») no está acá y no la marca.
  static let deOtroIdioma: Set<String> = [
    "the", "you", "are", "was", "were", "is", "it", "this", "that", "what", "where", "how", "and", "but",
    "of", "to", "we", "they", "my", "your", "none", "see", "yeah", "thank", "thanks",
    "je", "oui", "du", "est", "les", "des", "une",
  ]

  /// Las más comunes del español: una sola en la frase y la frase se queda.
  static let delEspanol: Set<String> = [
    "de", "la", "el", "que", "y", "a", "en", "no", "si", "ya", "lo", "un", "una", "es", "con", "por", "para",
    "me", "te", "se", "los", "las", "del", "al", "pero", "como", "eso", "esto", "esta", "bueno", "claro",
    "oye", "pues", "po", "mi", "tu", "su", "le", "mas", "muy", "yo", "ah", "eh",
  ]

  /// Si la reunión se habla en español. En una reunión en inglés una frase
  /// corta en inglés es habla, y la regla de idioma no corre.
  public static func esEnEspanol(_ palabras: [PalabraDelGuion]) -> Bool {
    var espanol = 0
    var otro = 0
    for palabra in palabras {
      let clave = TextoPlegado.palabra(palabra.texto)
      if delEspanol.contains(clave) {
        espanol += 1
      } else if deOtroIdioma.contains(clave) {
        otro += 1
      }
    }
    return espanol > otro * 3
  }

  /// Si una frase —las palabras de una voz hasta un punto o una pausa— es
  /// algo que nadie dijo.
  public static func esFantasma(_ textos: [String], reunionEnEspanol: Bool = true) -> Bool {
    guard !textos.isEmpty, textos.count <= palabrasMaximas else { return false }
    let claves = textos.map(TextoPlegado.palabra)
    // Sólo sonidos y sílabas en bucle.
    var soloRuido = true
    for (texto, clave) in zip(textos, claves) where !sonidos.contains(clave) && !esBucleDeSilaba(texto) {
      soloRuido = false
    }
    if soloRuido { return true }
    guard reunionEnEspanol else { return false }
    for clave in claves where delEspanol.contains(clave) { return false }
    for (texto, clave) in zip(textos, claves) where deOtroIdioma.contains(clave) || tieneElision(texto) {
      return true
    }
    return false
  }

  /// «pa-pa-pa-pa-pa.»: la misma sílaba, con guiones, cuatro veces o más.
  static func esBucleDeSilaba(_ texto: String) -> Bool {
    let partes = TextoPlegado.plegar(texto).split(separator: "-").map { TextoPlegado.palabra(String($0)) }
      .filter { !$0.isEmpty }
    guard partes.count >= vueltasDeSilaba, let primera = partes.first else { return false }
    return partes.allSatisfy { $0 == primera }
  }

  /// «J'ai», «they're», «I'm»: un apóstrofo entre letras no es español.
  static func tieneElision(_ texto: String) -> Bool {
    let letras = Array(texto)
    guard letras.count >= 3 else { return false }
    for i in 1..<(letras.count - 1) where letras[i] == "'" || letras[i] == "’" {
      if letras[i - 1].isLetter, letras[i + 1].isLetter { return true }
    }
    return false
  }
}
