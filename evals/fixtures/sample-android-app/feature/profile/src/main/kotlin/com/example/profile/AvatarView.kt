package com.example.profile

import android.content.Context
import android.graphics.Canvas
import android.graphics.Color
import android.graphics.Paint
import android.view.View

class AvatarView(context: Context) : View(context) {
    override fun onDraw(canvas: Canvas) {
        val paint = Paint().apply { color = Color.BLUE }
        canvas.drawCircle(width / 2f, height / 2f, width / 2f, paint)
    }
}
