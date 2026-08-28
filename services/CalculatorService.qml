import QtQuick

QtObject {
    function search(query) {
        var expression = String(query || "").trim()
        if (!expression || !/^[0-9+*/().%\-\s]+$/.test(expression)) return []
        try {
            var value = Function("return (" + expression + ")")()
            if (!isFinite(value)) return []
            return [{ id: expression, title: String(value), subtitle: expression, provider: "calculator", value: String(value) }]
        } catch (error) { return [] }
    }
}
