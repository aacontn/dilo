import Foundation

/// Lo que Parakeet escribe cuando se queda pegado sobre una pista larga: la
/// misma sílaba o la misma frase corta, vuelta tras vuelta. En la reunión del
/// 2026-11-02 la pista `ellos` traía «pa» 21 veces seguidas.
///
/// Es la regla de `DetectorDeBucles.colapsar` del dictado, pero sobre las
/// palabras con tiempo de una pista: una frase de una a cuatro palabras que
/// da vueltas seguidas queda en su primera vuelta. Una palabra sola necesita
/// cuatro: tres son habla («no, no, no»). Una frase de dos palabras o más,
/// tres: nadie dice «te lo mando» tres veces seguidas sin nada entremedio, y
/// en la reunión del 2026-11-02 quedaban unos quince de esos en el guion.
public enum BuclesDeLaPista {
  public static let vueltasMinimas = 4
  public static let vueltasMinimasDeUnaFrase = 3
  public static let palabrasMaximasPorVuelta = 4

  public static func colapsar(_ palabras: [PalabraDeLaPista]) -> [PalabraDeLaPista] {
    var palabras = palabras
    var claves = palabras.map { clave($0.texto) }
    for largo in stride(from: palabrasMaximasPorVuelta, through: 1, by: -1) {
      var i = 0
      let minimas = largo == 1 ? vueltasMinimas : vueltasMinimasDeUnaFrase
      while i + largo * minimas <= palabras.count {
        let patron = Array(claves[i..<i + largo])
        guard patron.contains(where: { !$0.isEmpty }) else {
          i += 1
          continue
        }
        var vueltas = 1
        while i + largo * (vueltas + 1) <= palabras.count,
          Array(claves[(i + largo * vueltas)..<(i + largo * (vueltas + 1))]) == patron
        {
          vueltas += 1
        }
        if vueltas >= minimas {
          palabras.removeSubrange((i + largo)..<(i + largo * vueltas))
          claves.removeSubrange((i + largo)..<(i + largo * vueltas))
        }
        i += 1
      }
    }
    return palabras
  }

  /// La palabra sin mayúsculas, tildes ni puntuación: «Pa,» y «pa» son la
  /// misma vuelta.
  static func clave(_ texto: String) -> String {
    texto.folding(options: [.caseInsensitive, .diacriticInsensitive], locale: Locale(identifier: "es"))
      .filter { $0.isLetter || $0.isNumber }
  }
}
