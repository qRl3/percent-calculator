package ua.pkng.percentcalculator

import android.os.Bundle
import android.widget.Button
import android.widget.EditText
import android.widget.TextView
import androidx.appcompat.app.AppCompatActivity

class MainActivity : AppCompatActivity() {

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        setContentView(R.layout.activity_main)

        val editNumber = findViewById<EditText>(R.id.editNumber)
        val editPercent = findViewById<EditText>(R.id.editPercent)
        val textResult = findViewById<TextView>(R.id.textResult)

        findViewById<Button>(R.id.btnCalculate).setOnClickListener {
            val number = editNumber.text.toString().replace(',', '.').toDoubleOrNull()
            val percent = editPercent.text.toString().replace(',', '.').toDoubleOrNull()

            if (number == null || percent == null) {
                textResult.text = getString(R.string.error_input)
                return@setOnClickListener
            }

            // результат = число * відсоток / 100
            val result = number * percent / 100
            textResult.text = "Результат: ${format(number)} × ${format(percent)}% = ${format(result)}"
        }
    }

    // 30.0 -> "30", 12.5 -> "12.5"
    private fun format(value: Double): String =
        if (value % 1.0 == 0.0) value.toLong().toString() else "%.2f".format(value).trimEnd('0').trimEnd('.', ',')
}
