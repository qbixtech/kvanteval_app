package com.example.flutter_kvant_app

import android.app.Activity
import android.content.ContentValues
import android.content.Intent
import android.graphics.Canvas
import android.graphics.Color
import android.graphics.Paint
import android.graphics.RectF
import android.graphics.Typeface
import android.graphics.pdf.PdfDocument
import android.os.Build
import android.os.Environment
import android.provider.MediaStore
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.io.ByteArrayOutputStream
import java.io.File
import java.io.FileOutputStream
import java.nio.charset.StandardCharsets
import java.util.concurrent.Executors
import kotlin.math.max

class MainActivity : FlutterActivity() {
    private var pendingJsonPickResult: MethodChannel.Result? = null
    private val ioExecutor = Executors.newSingleThreadExecutor()

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            STORAGE_CHANNEL,
        ).setMethodCallHandler { call, result ->
            when (call.method) {
                "filesDir" -> result.success(applicationContext.filesDir.absolutePath)
                else -> result.notImplemented()
            }
        }

        MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            EXPORT_CHANNEL,
        ).setMethodCallHandler { call, result ->
            when (call.method) {
                "saveText" -> {
                    val filename = call.argument<String>("filename")
                    val mimeType = call.argument<String>("mimeType")
                    val content = call.argument<String>("content")

                    if (filename.isNullOrBlank() || mimeType.isNullOrBlank() || content == null) {
                        result.error(
                            "BAD_ARGS",
                            "filename, mimeType and content are required",
                            null,
                        )
                        return@setMethodCallHandler
                    }

                    runInBackground(result) {
                        val bytes = content.toByteArray(StandardCharsets.UTF_8)
                        saveBytesToDownloads(
                            filename,
                            mimeType.substringBefore(";"),
                            bytes,
                        )
                    }
                }

                "savePdfReport" -> {
                    val filename = call.argument<String>("filename")
                    val report = call.argument<Map<String, Any?>>("report")

                    if (filename.isNullOrBlank() || report == null) {
                        result.error("BAD_ARGS", "filename and report are required", null)
                        return@setMethodCallHandler
                    }

                    runInBackground(result) {
                        val bytes = createReportPdf(report)
                        saveBytesToDownloads(filename, "application/pdf", bytes)
                    }
                }

                "pickJsonText" -> openJsonPicker(result)

                else -> result.notImplemented()
            }
        }
    }

    // Тяжёлая работа (PDF, запись файла) выполняется в фоне;
    // ответ MethodChannel всегда возвращается в главном потоке.
    private fun runInBackground(result: MethodChannel.Result, block: () -> String) {
        ioExecutor.execute {
            try {
                val value = block()
                runOnUiThread { result.success(value) }
            } catch (error: Exception) {
                runOnUiThread { result.error("EXPORT_FAILED", error.message, null) }
            }
        }
    }

    override fun onDestroy() {
        ioExecutor.shutdown()
        super.onDestroy()
    }

    override fun onActivityResult(requestCode: Int, resultCode: Int, data: Intent?) {
        if (requestCode == PICK_JSON_REQUEST_CODE) {
            val pendingResult = pendingJsonPickResult
            pendingJsonPickResult = null

            if (pendingResult == null) {
                super.onActivityResult(requestCode, resultCode, data)
                return
            }

            if (resultCode != Activity.RESULT_OK) {
                pendingResult.success(null)
                return
            }

            val uri = data?.data
            if (uri == null) {
                pendingResult.success(null)
                return
            }

            try {
                val content = applicationContext.contentResolver.openInputStream(uri)?.use { stream ->
                    stream.bufferedReader(StandardCharsets.UTF_8).readText()
                }
                pendingResult.success(content)
            } catch (error: Exception) {
                pendingResult.error("IMPORT_FAILED", error.message, null)
            }
            return
        }

        super.onActivityResult(requestCode, resultCode, data)
    }

    private fun openJsonPicker(result: MethodChannel.Result) {
        if (pendingJsonPickResult != null) {
            result.error("IMPORT_BUSY", "Another JSON import is already active", null)
            return
        }

        pendingJsonPickResult = result
        val intent = Intent(Intent.ACTION_OPEN_DOCUMENT).apply {
            addCategory(Intent.CATEGORY_OPENABLE)
            type = "application/json"
            putExtra(
                Intent.EXTRA_MIME_TYPES,
                arrayOf("application/json", "text/json", "text/plain", "application/octet-stream"),
            )
        }

        try {
            startActivityForResult(intent, PICK_JSON_REQUEST_CODE)
        } catch (error: Exception) {
            pendingJsonPickResult = null
            result.error("IMPORT_UNAVAILABLE", error.message, null)
        }
    }

    private fun saveBytesToDownloads(
        filename: String,
        mimeType: String,
        bytes: ByteArray,
    ): String {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
            val values = ContentValues().apply {
                put(MediaStore.MediaColumns.DISPLAY_NAME, filename)
                put(MediaStore.MediaColumns.MIME_TYPE, mimeType)
                put(MediaStore.MediaColumns.RELATIVE_PATH, Environment.DIRECTORY_DOWNLOADS)
                put(MediaStore.MediaColumns.IS_PENDING, 1)
            }

            val resolver = applicationContext.contentResolver
            val uri = resolver.insert(MediaStore.Downloads.EXTERNAL_CONTENT_URI, values)
                ?: throw IllegalStateException("Cannot create Downloads entry")

            resolver.openOutputStream(uri)?.use { stream ->
                stream.write(bytes)
            } ?: throw IllegalStateException("Cannot open Downloads output stream")

            values.clear()
            values.put(MediaStore.MediaColumns.IS_PENDING, 0)
            resolver.update(uri, values, null, null)

            return uri.toString()
        }

        val downloads = Environment.getExternalStoragePublicDirectory(
            Environment.DIRECTORY_DOWNLOADS,
        )
        if (!downloads.exists() && !downloads.mkdirs()) {
            throw IllegalStateException("Cannot create Downloads directory")
        }

        val file = uniqueFile(downloads, filename)
        FileOutputStream(file).use { stream -> stream.write(bytes) }
        return file.absolutePath
    }

    private fun createReportPdf(report: Map<String, Any?>): ByteArray {
        val document = PdfDocument()
        val pageWidth = 595
        val pageHeight = 842
        val margin = 36f
        val contentBottom = pageHeight - margin
        var pageNumber = 0
        var page: PdfDocument.Page? = null
        var canvas = Canvas()

        val titlePaint = Paint(Paint.ANTI_ALIAS_FLAG).apply {
            color = Color.rgb(17, 24, 39)
            textSize = 25f
            typeface = Typeface.create(Typeface.SANS_SERIF, Typeface.BOLD)
        }
        val subtitlePaint = Paint(Paint.ANTI_ALIAS_FLAG).apply {
            color = Color.rgb(75, 85, 99)
            textSize = 11.5f
            typeface = Typeface.create(Typeface.SANS_SERIF, Typeface.NORMAL)
        }
        val sectionPaint = Paint(Paint.ANTI_ALIAS_FLAG).apply {
            color = Color.rgb(17, 24, 39)
            textSize = 13f
            typeface = Typeface.create(Typeface.SANS_SERIF, Typeface.BOLD)
        }
        val bodyPaint = Paint(Paint.ANTI_ALIAS_FLAG).apply {
            color = Color.rgb(31, 41, 55)
            textSize = 9.5f
            typeface = Typeface.create(Typeface.SANS_SERIF, Typeface.NORMAL)
        }
        val bodyBoldPaint = Paint(bodyPaint).apply {
            typeface = Typeface.create(Typeface.SANS_SERIF, Typeface.BOLD)
        }
        val smallPaint = Paint(Paint.ANTI_ALIAS_FLAG).apply {
            color = Color.rgb(107, 114, 128)
            textSize = 8.2f
            typeface = Typeface.create(Typeface.SANS_SERIF, Typeface.NORMAL)
        }
        val whitePaint = Paint(bodyBoldPaint).apply { color = Color.WHITE }
        val linePaint = Paint(Paint.ANTI_ALIAS_FLAG).apply {
            color = Color.rgb(209, 213, 219)
            strokeWidth = 1f
            style = Paint.Style.STROKE
        }
        val headerFillPaint = Paint(Paint.ANTI_ALIAS_FLAG).apply {
            color = Color.rgb(37, 99, 235)
            style = Paint.Style.FILL
        }
        val softFillPaint = Paint(Paint.ANTI_ALIAS_FLAG).apply {
            color = Color.rgb(248, 250, 252)
            style = Paint.Style.FILL
        }

        fun startPage(): Float {
            pageNumber += 1
            val nextPage = document.startPage(
                PdfDocument.PageInfo.Builder(pageWidth, pageHeight, pageNumber).create(),
            )
            page = nextPage
            canvas = nextPage.canvas

            if (pageNumber == 1) {
                canvas.drawText(text(report["title"], "Кванториум"), margin, 54f, titlePaint)
                canvas.drawText(
                    text(report["subtitle"], "Система оценивания проектов"),
                    margin,
                    74f,
                    subtitlePaint,
                )

                val metaLeft = margin
                val metaTop = 94f
                val metaWidth = pageWidth - margin * 2
                canvas.drawRoundRect(
                    RectF(metaLeft, metaTop, metaLeft + metaWidth, metaTop + 58f),
                    10f,
                    10f,
                    softFillPaint,
                )
                canvas.drawRoundRect(
                    RectF(metaLeft, metaTop, metaLeft + metaWidth, metaTop + 58f),
                    10f,
                    10f,
                    linePaint,
                )
                canvas.drawText("Эксперт: ${text(report["expertName"])}", metaLeft + 14f, metaTop + 22f, bodyBoldPaint)
                canvas.drawText("Дата: ${text(report["date"])}", metaLeft + 14f, metaTop + 42f, bodyPaint)
                canvas.drawText(
                    "Проектов: ${text(report["projectsCount"])}   Оценено: ${text(report["evaluatedCount"])}   Средний балл: ${text(report["averageScore"])} / ${text(report["maxScore"])}",
                    metaLeft + 230f,
                    metaTop + 33f,
                    bodyPaint,
                )
                return 186f
            }

            canvas.drawText("Кванториум · отчёт", margin, 34f, bodyBoldPaint)
            canvas.drawText("стр. $pageNumber", pageWidth - margin - 32f, 34f, smallPaint)
            return 58f
        }

        fun finishPage() {
            document.finishPage(page ?: throw IllegalStateException("PDF page was not started"))
        }

        var y = startPage()
        canvas.drawText("Рейтинг проектов", margin, y, sectionPaint)
        y += 16f

        val columns = floatArrayOf(28f, 176f, 62f, 56f, 73f, 128f)
        val xPositions = FloatArray(columns.size)
        var cursorX = margin
        for (index in columns.indices) {
            xPositions[index] = cursorX
            cursorX += columns[index]
        }

        fun drawTableHeader(top: Float): Float {
            val height = 24f
            canvas.drawRoundRect(
                RectF(margin, top, pageWidth - margin, top + height),
                6f,
                6f,
                headerFillPaint,
            )
            val labels = listOf("#", "Проект", "Тип", "Балл", "Уровень", "Компетенции")
            labels.forEachIndexed { index, label ->
                canvas.drawText(label, xPositions[index] + 6f, top + 16f, whitePaint)
            }
            return top + height
        }

        y = drawTableHeader(y)

        val projects = report["projects"] as? List<*> ?: emptyList<Any?>()
        projects.forEach { rawProject ->
            val project = rawProject as? Map<*, *> ?: return@forEach
            val title = text(project["title"], "Без названия")
            val leader = text(project["leader"])
            val authors = text(project["authors"])
            val comment = text(project["comment"])
            val score = text(project["totalScore"])
            val grade = text(project["grade"])
            val type = text(project["type"])
            val rank = text(project["rank"])
            val scores = (project["scores"] as? List<*>)
                ?.mapNotNull { item ->
                    val scoreItem = item as? Map<*, *> ?: return@mapNotNull null
                    "${text(scoreItem["name"])}: ${text(scoreItem["value"])}"
                }
                ?.joinToString(", ")
                ?: ""

            val titleLines = wrapLines(title, bodyBoldPaint, columns[1] - 10f, 2)
            val leaderLines = wrapLines("Руководитель: $leader", smallPaint, columns[1] - 10f, 1)
            val authorLines = if (authors.isBlank()) {
                emptyList()
            } else {
                wrapLines("Авторы: $authors", smallPaint, columns[1] - 10f, 1)
            }
            val commentLines = if (comment.isBlank()) {
                emptyList()
            } else {
                wrapLines("Комментарий: $comment", smallPaint, columns[1] - 10f, 2)
            }
            val scoreLines = wrapLines(scores, smallPaint, columns[5] - 10f, 3)
            val textRows = max(
                titleLines.size + leaderLines.size + authorLines.size + commentLines.size,
                max(2, scoreLines.size),
            )
            val rowHeight = max(48f, 12f + textRows * 11f)

            if (y + rowHeight > contentBottom) {
                finishPage()
                y = startPage()
                y = drawTableHeader(y)
            }

            val rowTop = y
            canvas.drawRect(RectF(margin, rowTop, pageWidth - margin, rowTop + rowHeight), softFillPaint)
            canvas.drawRect(RectF(margin, rowTop, pageWidth - margin, rowTop + rowHeight), linePaint)

            canvas.drawText(rank, xPositions[0] + 6f, rowTop + 17f, bodyBoldPaint)

            var projectY = rowTop + 17f
            titleLines.forEach {
                canvas.drawText(it, xPositions[1] + 6f, projectY, bodyBoldPaint)
                projectY += 11f
            }
            leaderLines.forEach {
                canvas.drawText(it, xPositions[1] + 6f, projectY, smallPaint)
                projectY += 10f
            }
            authorLines.forEach {
                canvas.drawText(it, xPositions[1] + 6f, projectY, smallPaint)
                projectY += 10f
            }
            commentLines.forEach {
                canvas.drawText(it, xPositions[1] + 6f, projectY, smallPaint)
                projectY += 10f
            }

            drawWrappedLines(canvas, wrapLines(type, bodyPaint, columns[2] - 10f, 2), xPositions[2] + 6f, rowTop + 17f, bodyPaint, 11f)
            canvas.drawText(score, xPositions[3] + 6f, rowTop + 17f, bodyBoldPaint)
            drawWrappedLines(canvas, wrapLines(grade, bodyBoldPaint, columns[4] - 10f, 2), xPositions[4] + 6f, rowTop + 17f, bodyBoldPaint, 11f)
            drawWrappedLines(canvas, scoreLines, xPositions[5] + 6f, rowTop + 17f, smallPaint, 10f)

            y += rowHeight
        }

        if (projects.isEmpty()) {
            canvas.drawText("Нет проектов для отчёта", margin, y + 22f, bodyPaint)
        }

        return try {
            finishPage()
            val output = ByteArrayOutputStream()
            document.writeTo(output)
            output.toByteArray()
        } finally {
            document.close()
        }
    }

    private fun drawWrappedLines(
        canvas: Canvas,
        lines: List<String>,
        x: Float,
        startY: Float,
        paint: Paint,
        lineHeight: Float,
    ) {
        var y = startY
        lines.forEach { line ->
            canvas.drawText(line, x, y, paint)
            y += lineHeight
        }
    }

    private fun wrapLines(
        value: String,
        paint: Paint,
        maxWidth: Float,
        maxLines: Int,
    ): List<String> {
        val clean = value.replace(WHITESPACE_REGEX, " ").trim()
        if (clean.isBlank()) return emptyList()

        val words = clean.split(" ")
        val lines = mutableListOf<String>()
        var current = ""

        fun appendCurrent() {
            if (current.isNotBlank()) {
                lines.add(current)
                current = ""
            }
        }

        var truncated = false
        for (word in words) {
            val candidate = if (current.isBlank()) word else "$current $word"
            if (paint.measureText(candidate) <= maxWidth) {
                current = candidate
            } else {
                appendCurrent()
                if (paint.measureText(word) <= maxWidth) {
                    current = word
                } else {
                    current = ellipsize(word, paint, maxWidth)
                    appendCurrent()
                }
            }

            if (lines.size == maxLines) {
                truncated = true
                break
            }
        }
        appendCurrent()

        if (lines.size > maxLines) {
            return lines.take(maxLines - 1) + ellipsize(lines[maxLines - 1], paint, maxWidth)
        }
        if (truncated && lines.isNotEmpty()) {
            lines[maxLines - 1] = ellipsize(lines[maxLines - 1], paint, maxWidth)
        }
        return lines
    }

    private fun ellipsize(value: String, paint: Paint, maxWidth: Float): String {
        if (paint.measureText(value) <= maxWidth) return value
        var text = value
        while (text.length > 1 && paint.measureText("$text…") > maxWidth) {
            text = text.dropLast(1)
        }
        return "$text…"
    }

    private fun text(value: Any?, fallback: String = ""): String {
        return value?.toString()?.trim().orEmpty().ifBlank { fallback }
    }

    private fun uniqueFile(directory: File, filename: String): File {
        val dotIndex = filename.lastIndexOf('.')
        val base = if (dotIndex == -1) filename else filename.substring(0, dotIndex)
        val extension = if (dotIndex == -1) "" else filename.substring(dotIndex)
        var file = File(directory, filename)
        var counter = 1

        while (file.exists()) {
            file = File(directory, "$base ($counter)$extension")
            counter++
        }

        return file
    }

    private companion object {
        const val EXPORT_CHANNEL = "kvantorium_eval/export"
        const val STORAGE_CHANNEL = "kvantorium_eval/storage"
        const val PICK_JSON_REQUEST_CODE = 7314
        val WHITESPACE_REGEX = Regex("\\s+")
    }
}
