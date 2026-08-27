//============================================================
// Omega Minimal —— 简约指针表盘（欧米伽风格，个人使用）
// Garmin Forerunner 255 · 260x260 圆形屏
//
// 设计要点：
//   - 只有时针+分针，无秒针（省电、极简）
//   - 无日期星期
//   - Ω + OMEGA 字标（代码矢量绘制，近似还原）
//   - 碟飞风格棒状小时刻度 + 分钟轨道
//   - 表盘下方星座五角星
//   - 纯黑背景（MIP 屏黑底最省电、白元素对比最强）
//============================================================

import Toybox.Application;
import Toybox.Graphics;
import Toybox.Lang;
import Toybox.Math;
import Toybox.System;
import Toybox.WatchUi;

//------------------------------------------------------------
// 应用入口
//------------------------------------------------------------
class AnalogFaceApp extends Application.AppBase {

    function initialize() {
        AppBase.initialize();
    }

    function onStart(state as Dictionary?) as Void {
    }

    function onStop(state as Dictionary?) as Void {
    }

    function getInitialView() as [Views] or [Views, InputDelegates] {
        return [new AnalogFaceView()];
    }
}

//------------------------------------------------------------
// 表盘主视图
//------------------------------------------------------------
class AnalogFaceView extends WatchUi.WatchFace {

    const CENTER_X = 130;        // 圆心 X（260x260）
    const CENTER_Y = 130;        // 圆心 Y

    const HOUR_HAND_LEN = 48;    // 时针长度（长而纤细）
    const MINUTE_HAND_LEN = 80;  // 分针长度（长而纤细）

    function initialize() {
        WatchFace.initialize();
    }

    function onUpdate(dc as Dc) as Void {
        // 纯黑背景（MIP 屏黑底省电，白元素最清晰）
        dc.setColor(Graphics.COLOR_BLACK, Graphics.COLOR_BLACK);
        dc.clear();

        drawHourMarkers(dc);
        drawOmegaLogo(dc);
        drawStar(dc);

        var clockTime = System.getClockTime();
        drawHands(dc, clockTime.hour, clockTime.min, clockTime.sec);
        drawCenterCap(dc);
    }

    // ---- 小时刻度（整数点位双条、其余单条；6 点短双条贴边）+ 分钟小刻度 ----
    function drawHourMarkers(dc as Dc) as Void {
        dc.setColor(Graphics.COLOR_WHITE, Graphics.COLOR_TRANSPARENT);
        // 分钟小刻度（大刻度之间，共 48 个）
        drawMinuteTicks(dc);
        // 小时大刻度
        for (var i = 0; i < 12; i++) {
            var angle = Math.toRadians(i * 30.0);
            var isCardinal = (i == 0 || i == 3 || i == 6 || i == 9);  // 12,3,6,9
            if (!isCardinal) {
                // 单条（长、细、圆润）
                drawBar(dc, angle, 95, 34.0, 2.0, 0.0);
            } else if (i == 6) {
                // 6 点短双条，贴到表盘边缘（外端 r=112）
                drawBar(dc, angle, 104, 16.0, 2.0, 2.5);
                drawBar(dc, angle, 104, 16.0, 2.0, -2.5);
            } else {
                // 12/3/9 双条
                drawBar(dc, angle, 95, 34.0, 2.0, 2.5);
                drawBar(dc, angle, 95, 34.0, 2.0, -2.5);
            }
        }
    }

    // 分钟小刻度：非整点位置的小细线（细长，贴近表盘边缘，用直线绘制避免锯齿）
    function drawMinuteTicks(dc as Dc) as Void {
        dc.setPenWidth(1);
        for (var i = 0; i < 60; i++) {
            if (i % 5 == 0) {
                continue;  // 整点位置由大刻度占据
            }
            var angle = Math.toRadians(i * 6.0);
            var dirX = Math.sin(angle);
            var dirY = -Math.cos(angle);
            dc.drawLine(
                (CENTER_X + 104 * dirX).toNumber(),
                (CENTER_Y + 104 * dirY).toNumber(),
                (CENTER_X + 112 * dirX).toNumber(),
                (CENTER_Y + 112 * dirY).toNumber()
            );
        }
        dc.setPenWidth(1);
    }

    // 沿径向画一根刻度条：centerRadius 为条中心所在半径，offset 为沿垂直方向的偏移
    function drawBar(dc as Dc, angle as Float, centerRadius as Number, length as Float, width as Float, offset as Float) as Void {
        var dirX = Math.sin(angle);   // 径向方向（12 点为向上）
        var dirY = -Math.cos(angle);
        var perpX = Math.cos(angle);  // 垂直方向
        var perpY = Math.sin(angle);
        var cx = CENTER_X + centerRadius * dirX + offset * perpX;
        var cy = CENTER_Y + centerRadius * dirY + offset * perpY;
        var hl = length / 2.0;
        var hw = width / 2.0;
        var pts = new [4];
        pts[0] = [(cx + hl * dirX + hw * perpX).toNumber(), (cy + hl * dirY + hw * perpY).toNumber()];
        pts[1] = [(cx + hl * dirX - hw * perpX).toNumber(), (cy + hl * dirY - hw * perpY).toNumber()];
        pts[2] = [(cx - hl * dirX - hw * perpX).toNumber(), (cy - hl * dirY - hw * perpY).toNumber()];
        pts[3] = [(cx - hl * dirX + hw * perpX).toNumber(), (cy - hl * dirY + hw * perpY).toNumber()];
        dc.fillPolygon(pts);
        // 圆润端头（宽 ≥2 时加圆角）
        var rEnd = (width / 2.0).toNumber();
        if (rEnd >= 1) {
            dc.fillCircle((cx + hl * dirX).toNumber(), (cy + hl * dirY).toNumber(), rEnd);
            dc.fillCircle((cx - hl * dirX).toNumber(), (cy - hl * dirY).toNumber(), rEnd);
        }
    }

    // ---- 欧米伽 Ω logo（官方矢量裁剪，白色位图）----
    function drawOmegaLogo(dc as Dc) as Void {
        var bmp = WatchUi.loadResource(Rez.Drawables.OmegaSymbol);
        var w = bmp.getWidth();
        // 位置 y=79（用户指定）
        dc.drawBitmap((CENTER_X - w / 2).toNumber(), 79, bmp);
    }

    // ---- 星座五角星（3D 立体切面，MIP 原生红色板：亮红 + 暗红）----
    function drawStar(dc as Dc) as Void {
        var cx = CENTER_X;
        var cy = CENTER_Y + 77;   // 星心 y=207（用户指定）
        var ro = 12.0;   // 外半径（顶点）
        var ri = 5.0;    // 内半径（凹点）
        var tips = new [5];
        var notches = new [5];
        for (var i = 0; i < 5; i++) {
            var a = Math.toRadians(-90.0 + i * 72.0);
            tips[i] = [(cx + ro * Math.cos(a)).toNumber(), (cy + ro * Math.sin(a)).toNumber()];
            var b = Math.toRadians(-90.0 + i * 72.0 + 36.0);
            notches[i] = [(cx + ri * Math.cos(b)).toNumber(), (cy + ri * Math.sin(b)).toNumber()];
        }
        // 每只手臂两个切面，全部延伸到中心点（无中心多边形）
        for (var i = 0; i < 5; i++) {
            var t = tips[i];
            var nPrev = notches[(i + 4) % 5];
            var nNext = notches[i];
            dc.setColor(Graphics.COLOR_RED, Graphics.COLOR_TRANSPARENT);    // 亮面（受光）
            dc.fillPolygon([[t[0], t[1]], [nPrev[0], nPrev[1]], [cx, cy]]);
            dc.setColor(Graphics.COLOR_DK_RED, Graphics.COLOR_TRANSPARENT); // 暗面（背光）
            dc.fillPolygon([[t[0], t[1]], [cx, cy], [nNext[0], nNext[1]]]);
        }
    }

    // ---- 指针：简单基础款（佳明默认风格：锥形针），仅时针+分针 ----
    function drawHands(dc as Dc, hour as Number, minute as Number, second as Number) as Void {
        // 时针带分钟偏移，分针带秒偏移（走针更顺滑）
        var hourAngle = Math.toRadians((hour % 12 + minute / 60.0) * 30.0 - 90.0);
        var minuteAngle = Math.toRadians((minute + second / 60.0) * 6.0 - 90.0);

        drawHand(dc, hourAngle, HOUR_HAND_LEN, 5.0, Graphics.COLOR_WHITE);
        drawHand(dc, minuteAngle, MINUTE_HAND_LEN, 3.5, Graphics.COLOR_WHITE);
    }

    // 画一根简单锥形针（尖头，无尾巴）
    function drawHand(dc as Dc, angle as Float, length as Number, width as Float, color as Number) as Void {
        dc.setColor(color, Graphics.COLOR_TRANSPARENT);

        var tipX = CENTER_X + length * Math.cos(angle);
        var tipY = CENTER_Y + length * Math.sin(angle);
        var half = width / 2.0;
        var perp = angle + Math.PI / 2.0;

        var b1x = CENTER_X + half * Math.cos(perp);
        var b1y = CENTER_Y + half * Math.sin(perp);
        var b2x = CENTER_X - half * Math.cos(perp);
        var b2y = CENTER_Y - half * Math.sin(perp);

        dc.fillPolygon([
            [b1x.toNumber(), b1y.toNumber()],
            [tipX.toNumber(), tipY.toNumber()],
            [b2x.toNumber(), b2y.toNumber()]
        ]);
    }

    // ---- 中心轴帽 ----
    function drawCenterCap(dc as Dc) as Void {
        dc.setColor(Graphics.COLOR_WHITE, Graphics.COLOR_TRANSPARENT);
        dc.fillCircle(CENTER_X, CENTER_Y, 3);
        dc.setColor(Graphics.COLOR_BLACK, Graphics.COLOR_TRANSPARENT);
        dc.fillCircle(CENTER_X, CENTER_Y, 1);
    }
}
