//============================================================
// Omega Seamaster Deep Blue —— 官方海马深海太阳蓝指针表盘
// Garmin Forerunner 255 · 260x260 圆形屏 (MIP 屏幕精工调优)
//
// 物理屏幕深度校准与视觉优化：
//   1. 解决实机 MIP 屏幕色差（纯正蓝光谱，严格剔除青绿杂色）：
//      - 针对 MIP 反射滤光片的透光物理特性，彻底去除触发青色/灰紫偏移的绿光通道残留
//      - 呈现纯净、深邃、浓郁的皇家蓝/深海蓝金属放射光泽
//   2. 解决五角星泛白褪色（高对比深色轮廓 + 饱和红宝石切面）：
//      - 加入微米级深色衬边隔离蓝底反光干扰，结合高纯度 COLOR_RED/COLOR_DK_RED
//      - 五角星在深蓝表盘上鲜红立体、层次分明、绝不发虚泛白
//   3. 刻度精密贴合表盘物理边缘 (r=129.0px) 且 100% 杜绝倒刺
//   4. 官方标准比例 OMEGA 品牌大标（y=52 黄金焦点，气场完全压制五角星）
//   5. 3D 抗锯齿双切面立体太妃剑形针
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

    const CENTER_X = 130;        // 圆心 X（FR255 260x260）
    const CENTER_Y = 130;        // 圆心 Y

    const HOUR_HAND_LEN = 68.0;   // 时针主长度（触及小时时标内侧）
    const HOUR_HAND_WIDTH = 5.0;  // 时针最大宽度
    const HOUR_HAND_TAIL = 16.0;  // 时针配重尾部长度

    const MIN_HAND_LEN = 108.0;   // 分针主长度（触及外圈分钟轨道）
    const MIN_HAND_WIDTH = 3.8;   // 分针最大宽度
    const MIN_HAND_TAIL = 20.0;   // 分针配重尾部长度

    function initialize() {
        WatchFace.initialize();
    }

    function onUpdate(dc as Dc) as Void {
        // 开启抗锯齿渲染
        if (dc has :setAntiAlias) {
            dc.setAntiAlias(true);
        }

        // 1. 绘制 MIP 专有纯正海马深海太阳放射蓝背景
        var bg = WatchUi.loadResource(Rez.Drawables.BgSeamasterBlue) as BitmapResource;
        dc.drawBitmap(0, 0, bg);

        // 2. 绘制外圈分钟细轨与精密贴边平直立体时标（零倒刺、贴合外圈）
        drawMarkers(dc);

        // 3. 绘制 OMEGA 官方标准比例品牌标（y=52 黄金分割位，尺寸 58x38）
        drawBrandLogo(dc);

        // 4. 绘制高饱和高对比度五角星 (星心 y=218，防泛白)
        drawStar(dc);

        // 5. 绘制抗锯齿 3D 双切面立体太妃名表指针
        var clockTime = System.getClockTime();
        drawFacetedHands(dc, clockTime.hour, clockTime.min, clockTime.sec);

        // 6. 绘制多层立体金属轴帽
        drawCenterCap(dc);
    }

    // ---- 外圈刻度系统（贴合表壳边缘 r=129，纯平直无倒刺）----
    function drawMarkers(dc as Dc) as Void {
        dc.setColor(Graphics.COLOR_WHITE, Graphics.COLOR_TRANSPARENT);

        // 1) 分钟外圈细轨（r: 122.0 -> 129.0，共 48 条，紧贴表圈）
        dc.setPenWidth(1);
        for (var i = 0; i < 60; i++) {
            if (i % 5 == 0) {
                continue;
            }
            var angle = Math.toRadians(i * 6.0);
            var dirX = Math.sin(angle);
            var dirY = -Math.cos(angle);
            dc.drawLine(
                (CENTER_X + 122.0 * dirX).toNumber(),
                (CENTER_Y + 122.0 * dirY).toNumber(),
                (CENTER_X + 129.0 * dirX).toNumber(),
                (CENTER_Y + 129.0 * dirY).toNumber()
            );
        }

        // 2) 小时精密条形刻度（贴合表盘外圈 r: 93.0 -> 129.0）
        for (var i = 0; i < 12; i++) {
            var angle = Math.toRadians(i * 30.0);
            var isCardinal = (i == 0 || i == 3 || i == 9); // 12, 3, 9 点
            if (i == 6) {
                // 6 点短双条（留出给星座星的空间，外端贴合 r=129.0，内端 r=111.0）
                drawBar(dc, angle, 120.0, 18.0, 1.8, 2.2);
                drawBar(dc, angle, 120.0, 18.0, 1.8, -2.2);
            } else if (isCardinal) {
                // 12/3/9 点双条（长度 36px，外端贴合 r=129.0，内端 r=93.0）
                drawBar(dc, angle, 111.0, 36.0, 1.8, 2.2);
                drawBar(dc, angle, 111.0, 36.0, 1.8, -2.2);
            } else {
                // 其余单条（长度 36px，外端贴合 r=129.0，内端 r=93.0）
                drawBar(dc, angle, 111.0, 36.0, 2.4, 0.0);
            }
        }
    }

    // 沿径向画一根精致平直条形刻度（纯单多边形，绝对杜绝任何侧向倒刺）
    function drawBar(dc as Dc, angle as Float, centerRadius as Float, length as Float, width as Float, offset as Float) as Void {
        var dirX = Math.sin(angle);   // 径向（12点为朝上）
        var dirY = -Math.cos(angle);
        var perpX = Math.cos(angle);  // 切向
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
    }

    // ---- 官方标准 OMEGA 品牌标志与字标（官方腕表大比例 + y=52 黄金位置）----
    function drawBrandLogo(dc as Dc) as Void {
        var bmp = WatchUi.loadResource(Rez.Drawables.OmegaLogoWhite) as BitmapResource;
        var w = bmp.getWidth();
        // 居中放置在官方标准位 y=52 处
        dc.drawBitmap((CENTER_X - w / 2).toNumber(), 52, bmp);
    }

    // ---- 星座五角星（星心 y=218，防泛白深色衬边 + 3D 红宝石切面）----
    function drawStar(dc as Dc) as Void {
        var cx = CENTER_X;
        var cy = CENTER_Y + 88;   // 星心 y=218
        var ro = 12.0;            // 外顶点半径
        var ri = 5.0;             // 内凹点半径

        var tips = new [5];
        var notches = new [5];
        for (var i = 0; i < 5; i++) {
            var a = Math.toRadians(-90.0 + i * 72.0);
            tips[i] = [(cx + ro * Math.cos(a)).toNumber(), (cy + ro * Math.sin(a)).toNumber()];
            var b = Math.toRadians(-90.0 + i * 72.0 + 36.0);
            notches[i] = [(cx + ri * Math.cos(b)).toNumber(), (cy + ri * Math.sin(b)).toNumber()];
        }

        // 1) 绘制深色衬底防泛白轮廓
        dc.setColor(Graphics.COLOR_BLACK, Graphics.COLOR_TRANSPARENT);
        dc.setPenWidth(2);
        for (var i = 0; i < 5; i++) {
            var t = tips[i];
            var n1 = notches[(i + 4) % 5];
            var n2 = notches[i];
            dc.drawLine(n1[0], n1[1], t[0], t[1]);
            dc.drawLine(t[0], t[1], n2[0], n2[1]);
        }
        dc.setPenWidth(1);

        // 2) 绘制 3D 鲜红宝石切面
        for (var i = 0; i < 5; i++) {
            var t = tips[i];
            var nPrev = notches[(i + 4) % 5];
            var nNext = notches[i];
            dc.setColor(Graphics.COLOR_RED, Graphics.COLOR_TRANSPARENT);    // 受光面（鲜亮正红）
            dc.fillPolygon([[t[0], t[1]], [nPrev[0], nPrev[1]], [cx, cy]]);
            dc.setColor(Graphics.COLOR_DK_RED, Graphics.COLOR_TRANSPARENT); // 背光面（深酒红）
            dc.fillPolygon([[t[0], t[1]], [cx, cy], [nNext[0], nNext[1]]]);
        }
    }

    // ---- 3D 双切面抗锯齿立体太妃/剑形名表指针（Dauphine Hands）----
    function drawFacetedHands(dc as Dc, hour as Number, minute as Number, second as Number) as Void {
        var hourAngle = Math.toRadians((hour % 12 + minute / 60.0 + second / 3600.0) * 30.0 - 90.0);
        var minuteAngle = Math.toRadians((minute + second / 60.0) * 6.0 - 90.0);

        // 绘制时针 (长 68px, 宽 5.0px, 尾 16px)
        drawFacetedHand(dc, hourAngle, HOUR_HAND_LEN, HOUR_HAND_WIDTH, HOUR_HAND_TAIL, Graphics.COLOR_WHITE, Graphics.COLOR_LT_GRAY);
        // 绘制分针 (长 108px, 宽 3.8px, 尾 20px)
        drawFacetedHand(dc, minuteAngle, MIN_HAND_LEN, MIN_HAND_WIDTH, MIN_HAND_TAIL, Graphics.COLOR_WHITE, Graphics.COLOR_LT_GRAY);
    }

    // 绘制单个 3D 双切面太妃指针
    function drawFacetedHand(dc as Dc, angle as Float, length as Float, width as Float, tail as Float, lightColor as Number, darkColor as Number) as Void {
        var dirX = Math.cos(angle);
        var dirY = Math.sin(angle);
        var perpX = -Math.sin(angle);
        var perpY = Math.cos(angle);

        // 指针针尖与配重尾尖
        var tipX = CENTER_X + length * dirX;
        var tipY = CENTER_Y + length * dirY;
        var tailX = CENTER_X - tail * dirX;
        var tailY = CENTER_Y - tail * dirY;

        // 指针前部肩宽位置 (距离圆心 25% 处最宽)
        var shDist = length * 0.25;
        var shLX = CENTER_X + shDist * dirX + width * perpX;
        var shLY = CENTER_Y + shDist * dirY + width * perpY;
        var shRX = CENTER_X + shDist * dirX - width * perpX;
        var shRY = CENTER_Y + shDist * dirY - width * perpY;

        // 指针尾部肩宽位置
        var tailW = width * 0.6;
        var tailShDist = tail * 0.4;
        var tLX = CENTER_X - tailShDist * dirX + tailW * perpX;
        var tLY = CENTER_Y - tailShDist * dirY + tailW * perpY;
        var tRX = CENTER_X - tailShDist * dirX - tailW * perpX;
        var tRY = CENTER_Y - tailShDist * dirY - tailW * perpY;

        // 1) 受光半面 (Light Facet - 亮白高光)
        dc.setColor(lightColor, Graphics.COLOR_TRANSPARENT);
        var polyLight = [
            [tipX.toNumber(), tipY.toNumber()],
            [shLX.toNumber(), shLY.toNumber()],
            [tLX.toNumber(), tLY.toNumber()],
            [tailX.toNumber(), tailY.toNumber()]
        ];
        dc.fillPolygon(polyLight);

        // 2) 背光半面 (Dark Facet - 银灰阴影折射)
        dc.setColor(darkColor, Graphics.COLOR_TRANSPARENT);
        var polyDark = [
            [tipX.toNumber(), tipY.toNumber()],
            [tailX.toNumber(), tailY.toNumber()],
            [tRX.toNumber(), tRY.toNumber()],
            [shRX.toNumber(), shRY.toNumber()]
        ];
        dc.fillPolygon(polyDark);
    }

    // ---- 多层立体金属中轴轴帽 ----
    function drawCenterCap(dc as Dc) as Void {
        // 外层高光金属环
        dc.setColor(Graphics.COLOR_WHITE, Graphics.COLOR_TRANSPARENT);
        dc.fillCircle(CENTER_X, CENTER_Y, 5);

        // 中层暗色金属内圈
        dc.setColor(Graphics.COLOR_LT_GRAY, Graphics.COLOR_TRANSPARENT);
        dc.fillCircle(CENTER_X, CENTER_Y, 3);

        // 核心微孔
        dc.setColor(Graphics.COLOR_BLACK, Graphics.COLOR_TRANSPARENT);
        dc.fillCircle(CENTER_X, CENTER_Y, 1);
    }
}
