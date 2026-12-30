package com.cuadrilla.steps

import android.app.Activity
import android.os.Bundle
import android.widget.TextView

class PrivacyActivity : Activity() {
    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        val text = TextView(this)
        text.text = "Esta app lee tus pasos para calcular la experiencia y los stats de tu personaje. " +
            "Los pasos no salen del teléfono. Si te unes a una cuadrilla, se envían a su servidor tu " +
            "apodo, personaje, nivel, stats y daño. La ubicación de tu gimnasio se guarda solo en el teléfono."
        text.textSize = 18f
        text.setPadding(48, 160, 48, 48)
        setContentView(text)
    }
}
