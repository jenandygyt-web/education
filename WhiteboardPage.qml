import QtQuick 2.12
import "../Base"

Rectangle {
    id: whiteboardPage
    anchors.fill: parent
    color: "#ffffff"

    property var mainWindow: null
    property int courseId: 1
    property bool isTeacherMode: false

    property string currentTool: "pen"
    property string currentShape: "rect"
    property color penColor: "black"
    property real penWidth: 2
    property real eraserWidth: 20
    property bool colorPickerVisible: false


    function refreshContent() {
        console.log("刷新白板，courseId:", courseId)
        var json = whiteboardManager.loadDrawing(courseId)
        if (json && json !== "[]") {
            try {
                var data = JSON.parse(json)
                if (data.length > 0) {
                    canvas.paths = data
                    canvas.requestPaint()
                    if (!isTeacherMode) {
                        readOnlyMask.visible = false
                    }
                    console.log("白板刷新成功，路径数:", data.length)
                }
            } catch(e) {
                console.log("解析失败:", e)
            }
        }
    }


    // ============================================================
    // 学生端只读遮罩层
    // ============================================================
    Rectangle {
        id: readOnlyMask
        anchors.fill: parent
        visible: !isTeacherMode
        color: "#f5f7fa"
        z: 100

        Column {
            anchors.centerIn: parent
            spacing: 20 * Style.scale

            Text {
                text: "👀 观众模式"
                font.pixelSize: Style.fontSizeBig
                font.bold: true
                anchors.horizontalCenter: parent.horizontalCenter
                color: Style.textColor
            }

            Text {
                text: "等待教师开启白板..."
                font.pixelSize: Style.fontSizeLarge
                color: "#666"
                anchors.horizontalCenter: parent.horizontalCenter
            }

            // ---- 学生端刷新按钮 ----
            Rectangle {
                width: 140 * Style.scale
                height: 40 * Style.scale
                radius: Style.radiusSmall
                color: mouseRefresh.pressed ? Style.primaryPressed : Style.primaryColor
                anchors.horizontalCenter: parent.horizontalCenter

                Text {
                    anchors.centerIn: parent
                    text: "刷新白板内容"
                    color: "white"
                    font.pixelSize: Style.fontSizeNormal
                }

                MouseArea {
                    id: mouseRefresh
                    anchors.fill: parent
                    onClicked: {
                        console.log("学生端刷新白板，courseId:", courseId)
                        var json = whiteboardManager.loadDrawing(courseId)
                        console.log("加载数据:", json)
                        if (json && json !== "[]") {
                            try {
                                var data = JSON.parse(json)
                                if (data.length > 0) {
                                    canvas.paths = data
                                    canvas.requestPaint()
                                    console.log("刷新成功，路径数:", data.length)
                                    // 刷新后自动关闭遮罩，显示内容
                                    readOnlyMask.visible = false
                                } else {
                                    console.log("数据为空")
                                }
                            } catch(e) {
                                console.log("解析失败:", e)
                            }
                        } else {
                            console.log("没有数据")
                        }
                    }
                }
            }

            // ---- 重新显示遮罩的按钮 ----
            Rectangle {
                width: 100 * Style.scale
                height: 30 * Style.scale
                radius: Style.radiusSmall
                color: mouseHide.pressed ? "#cce0ff" : "#e0e0e0"
                anchors.horizontalCenter: parent.horizontalCenter

                Text {
                    anchors.centerIn: parent
                    text: "隐藏内容"
                    color: "#333"
                    font.pixelSize: Style.fontSizeSmall
                }

                MouseArea {
                    id: mouseHide
                    anchors.fill: parent
                    onClicked: {
                        readOnlyMask.visible = true
                    }
                }
            }
        }
    }


    // ---- 右上角刷新按钮 ----
    Rectangle {
        id: refreshBtn
        anchors.top: parent.top
        anchors.right: parent.right
        anchors.margins: 15 * Style.scale
        width: 40 * Style.scale
        height: 40 * Style.scale
        radius: 20 * Style.scale
        color: mouseRefreshBtn.pressed ? "#cce0ff" : "white"
        border.color: "#ccc"
        border.width: 1
        z: 50

        // 刷新图标（简单文字）
        Text {
            anchors.centerIn: parent
            text: "⟳"
            font.pixelSize: 22 * Style.scale
            color: "#333"
        }

        MouseArea {
            id: mouseRefreshBtn
            anchors.fill: parent
            onClicked: {
                whiteboardPage.refreshContent()
                // 可选：加一个闪动反馈
                refreshBtn.color = "#d4edda"
                refreshTimer.start()
            }
        }

        Timer {
            id: refreshTimer
            interval: 300
            onTriggered: {
                refreshBtn.color = "white"
            }
        }
    }


    // ============================================================
    // 画布
    // ============================================================
    Canvas {
        id: canvas
        anchors.fill: parent
        anchors.bottomMargin: 90 * Style.scale

        property real lastX: 0
        property real lastY: 0
        property bool drawing: false
        property var paths: []
        property real startX: 0
        property real startY: 0
        property bool hasStart: false

        property real eraserX: 0
        property real eraserY: 0
        property bool showEraser: false

        property real sizeW: 0
        property real sizeH: 0
        property bool showSize: false

        onPaint: {
            var ctx = getContext("2d");
            ctx.clearRect(0, 0, canvas.width, canvas.height);

            for (var i = 0; i < paths.length; ++i) {
                var path = paths[i];
                if (path.isEraser) continue;

                ctx.beginPath();
                ctx.strokeStyle = path.color;
                ctx.lineWidth = path.width;
                ctx.lineCap = "round";
                ctx.lineJoin = "round";

                if (path.type === "rect" || path.type === "square" || path.type === "circle" ||
                    path.type === "ellipse" || path.type === "parabola" || path.type === "hyperbola" ||
                    path.type === "triangle" || path.type === "trapezoid") {
                    if (path.points.length >= 2) {
                        var p1 = path.points[0], p2 = path.points[1];
                        var x1 = p1.x, y1 = p1.y, x2 = p2.x, y2 = p2.y;
                        var w = Math.abs(x2 - x1);
                        var h = Math.abs(y2 - y1);
                        var cx = (x1 + x2) / 2, cy = (y1 + y2) / 2;
                        var rx = w / 2, ry = h / 2;

                        switch (path.type) {
                        case "rect":
                            ctx.strokeRect(Math.min(x1, x2), Math.min(y1, y2), w, h);
                            break;
                        case "square":
                            var side = Math.min(w, h);
                            ctx.strokeRect(Math.min(x1, x2), Math.min(y1, y2), side, side);
                            break;
                        case "circle":
                            var radius = Math.max(w, h) / 2;
                            ctx.arc(cx, cy, radius, 0, Math.PI * 2);
                            ctx.stroke();
                            break;
                        case "ellipse":
                            ctx.ellipse(cx, cy, rx, ry, 0, 0, Math.PI * 2);
                            ctx.stroke();
                            break;
                        case "parabola":
                            ctx.moveTo(x1, y1);
                            ctx.quadraticCurveTo(cx, Math.min(y1, y2) - 50, x2, y2);
                            ctx.stroke();
                            break;
                        case "hyperbola":
                            ctx.moveTo(x1, y1);
                            ctx.bezierCurveTo(cx, Math.min(y1, y2) - 80, cx, Math.max(y1, y2) + 80, x2, y2);
                            ctx.stroke();
                            break;
                        case "triangle":
                            var baseLen = Math.max(w, h);
                            var xCenter = (x1 + x2) / 2;
                            var yBase = Math.max(y1, y2);
                            var height = baseLen * Math.sqrt(3) / 2;
                            ctx.moveTo(x1, yBase);
                            ctx.lineTo(x2, yBase);
                            ctx.lineTo(xCenter, yBase - height);
                            ctx.closePath();
                            ctx.stroke();
                            break;
                        case "trapezoid":
                            var bottom = Math.max(w, h);
                            var top = bottom * 0.6;
                            var yTop = Math.min(y1, y2);
                            var yBottom = Math.max(y1, y2);
                            var xCenter = (x1 + x2) / 2;
                            ctx.moveTo(x1, yBottom);
                            ctx.lineTo(x2, yBottom);
                            ctx.lineTo(xCenter + top/2, yTop);
                            ctx.lineTo(xCenter - top/2, yTop);
                            ctx.closePath();
                            ctx.stroke();
                            break;
                        }
                    }
                } else if (path.type === "line") {
                    if (path.points.length >= 2) {
                        ctx.moveTo(path.points[0].x, path.points[0].y);
                        ctx.lineTo(path.points[1].x, path.points[1].y);
                        ctx.stroke();
                    }
                } else {
                    for (var j = 0; j < path.points.length; ++j) {
                        var pt = path.points[j];
                        if (j === 0) ctx.moveTo(pt.x, pt.y);
                        else ctx.lineTo(pt.x, pt.y);
                    }
                    ctx.stroke();
                }
            }

            // 橡皮擦
            ctx.save();
            ctx.globalCompositeOperation = "destination-out";
            ctx.lineCap = "round";
            ctx.lineJoin = "round";

            for (i = 0; i < paths.length; ++i) {
                var eraserPath = paths[i];
                if (!eraserPath.isEraser) continue;

                ctx.beginPath();
                ctx.strokeStyle = "rgba(0,0,0,1)";
                ctx.lineWidth = eraserPath.width;
                for (var e = 0; e < eraserPath.points.length; ++e) {
                    var pt2 = eraserPath.points[e];
                    if (e === 0) ctx.moveTo(pt2.x, pt2.y);
                    else ctx.lineTo(pt2.x, pt2.y);
                }
                ctx.stroke();
            }
            ctx.restore();

            // 预览虚线
            if (hasStart && (currentTool === "shape" || currentTool === "line")) {
                ctx.beginPath();
                ctx.strokeStyle = penColor;
                ctx.lineWidth = penWidth;
                ctx.setLineDash([5 * Style.scale, 5 * Style.scale]);

                if (currentTool === "line") {
                    ctx.moveTo(startX, startY);
                    ctx.lineTo(lastX, lastY);
                } else {
                    var x1 = startX, y1 = startY, x2 = lastX, y2 = lastY;
                    var w = Math.abs(x2 - x1);
                    var h = Math.abs(y2 - y1);
                    var cx = (x1 + x2) / 2, cy = (y1 + y2) / 2;
                    var rx = w / 2, ry = h / 2;

                    switch (currentShape) {
                    case "rect":
                        ctx.strokeRect(Math.min(x1, x2), Math.min(y1, y2), w, h);
                        break;
                    case "square":
                        var side = Math.min(w, h);
                        ctx.strokeRect(Math.min(x1, x2), Math.min(y1, y2), side, side);
                        break;
                    case "circle":
                        var radius = Math.max(w, h) / 2;
                        ctx.arc(cx, cy, radius, 0, Math.PI * 2);
                        break;
                    case "ellipse":
                        ctx.ellipse(cx, cy, rx, ry, 0, 0, Math.PI * 2);
                        break;
                    case "parabola":
                        ctx.moveTo(x1, y1);
                        ctx.quadraticCurveTo(cx, Math.min(y1, y2) - 50, x2, y2);
                        break;
                    case "hyperbola":
                        ctx.moveTo(x1, y1);
                        ctx.bezierCurveTo(cx, Math.min(y1, y2) - 80, cx, Math.max(y1, y2) + 80, x2, y2);
                        break;
                    case "triangle":
                        var baseLen = Math.max(w, h);
                        var xCenter = (x1 + x2) / 2;
                        var yBase = Math.max(y1, y2);
                        var height = baseLen * Math.sqrt(3) / 2;
                        ctx.moveTo(x1, yBase);
                        ctx.lineTo(x2, yBase);
                        ctx.lineTo(xCenter, yBase - height);
                        ctx.closePath();
                        break;
                    case "trapezoid":
                        var bottom = Math.max(w, h);
                        var top = bottom * 0.6;
                        var yTop = Math.min(y1, y2);
                        var yBottom = Math.max(y1, y2);
                        var xCenter = (x1 + x2) / 2;
                        ctx.moveTo(x1, yBottom);
                        ctx.lineTo(x2, yBottom);
                        ctx.lineTo(xCenter + top/2, yTop);
                        ctx.lineTo(xCenter - top/2, yTop);
                        ctx.closePath();
                        break;
                    }
                }
                ctx.stroke();
                ctx.setLineDash([]);
            }

            // 尺寸提示
            if (showSize && hasStart && (currentTool === "shape" || currentTool === "line")) {
                ctx.save();
                ctx.fillStyle = "rgba(0,0,0,0.6)";
                var label = Math.round(Math.abs(lastX - startX)) + " × " + Math.round(Math.abs(lastY - startY));
                var tx = (startX + lastX) / 2 - 30;
                var ty = Math.min(startY, lastY) - 30;
                if (ty < 10) ty = 10;
                ctx.fillRect(tx - 5, ty - 20, 70, 25);
                ctx.fillStyle = "white";
                ctx.font = "12px sans-serif";
                ctx.fillText(label, tx, ty);
                ctx.restore();
            }

            // 橡皮擦光标
            if (showEraser && currentTool === "eraser") {
                ctx.beginPath();
                ctx.strokeStyle = "rgba(255, 0, 0, 0.6)";
                ctx.lineWidth = 1;
                ctx.arc(eraserX, eraserY, eraserWidth / 2, 0, Math.PI * 2);
                ctx.stroke();
                ctx.fillStyle = "rgba(255, 0, 0, 0.1)";
                ctx.fill();
            }
        }

        // ---- 鼠标事件（仅教师） ----
        MouseArea {
            id: mouseArea
            anchors.fill: parent
            hoverEnabled: true
            enabled: isTeacherMode
            cursorShape: currentTool === "eraser" ? Qt.BlankCursor : Qt.ArrowCursor

            onEntered: { canvas.showEraser = true; }
            onExited: { canvas.showEraser = false; }

            onPositionChanged: {
                canvas.eraserX = mouseX;
                canvas.eraserY = mouseY;
                if (currentTool === "eraser") canvas.requestPaint();
                if (!canvas.drawing) return;
                canvas.lastX = mouseX;
                canvas.lastY = mouseY;

                canvas.sizeW = Math.abs(mouseX - canvas.startX);
                canvas.sizeH = Math.abs(mouseY - canvas.startY);
                canvas.showSize = true;

                if (currentTool === "pen") {
                    var lastPath = canvas.paths[canvas.paths.length - 1];
                    if (lastPath && !lastPath.isEraser) {
                        lastPath.points.push({x: mouseX, y: mouseY});
                    }
                    canvas.requestPaint();
                } else if (currentTool === "eraser") {
                    var lastEraserPath = canvas.paths[canvas.paths.length - 1];
                    if (lastEraserPath && lastEraserPath.isEraser) {
                        lastEraserPath.points.push({x: mouseX, y: mouseY});
                    }
                    canvas.requestPaint();
                } else if (currentTool === "shape" || currentTool === "line") {
                    canvas.requestPaint();
                }
            }

            onPressed: {
                canvas.drawing = true;
                canvas.lastX = mouseX;
                canvas.lastY = mouseY;
                canvas.startX = mouseX;
                canvas.startY = mouseY;
                canvas.hasStart = true;
                canvas.showSize = true;

                if (currentTool === "pen") {
                    var newPath = {
                        type: "pen",
                        points: [{x: mouseX, y: mouseY}],
                        color: "" + penColor,
                        width: penWidth
                    };
                    canvas.paths.push(newPath);
                } else if (currentTool === "eraser") {
                    var eraserPath = {
                        type: "pen",
                        isEraser: true,
                        points: [{x: mouseX, y: mouseY}],
                        color: "transparent",
                        width: eraserWidth
                    };
                    canvas.paths.push(eraserPath);
                }
            }

            onReleased: {
                canvas.drawing = false;
                canvas.showSize = false;
                if (currentTool === "shape" || currentTool === "line") {
                    if (Math.abs(mouseX - canvas.startX) > 5 || Math.abs(mouseY - canvas.startY) > 5) {
                        var shapePath = {
                            type: currentTool === "line" ? "line" : currentShape,
                            points: [
                                {x: canvas.startX, y: canvas.startY},
                                {x: mouseX, y: mouseY}
                            ],
                            color: "" + penColor,
                            width: penWidth
                        };
                        canvas.paths.push(shapePath);
                    }
                    canvas.hasStart = false;
                    canvas.requestPaint();
                }
                // 教师画完后自动保存
                if (isTeacherMode && canvas.paths.length > 0) {
                    saveToJson()
                }
            }
        }
    }

    // ---- 工具栏（仅教师） ----
    Rectangle {
        anchors.bottom: parent.bottom
        anchors.left: parent.left
        anchors.right: parent.right
        height: 90 * Style.scale
        color: "#e0e0e0"
        visible: isTeacherMode

        Column {
            anchors.fill: parent
            anchors.margins: 5 * Style.scale
            spacing: 5 * Style.scale

            Row {
                spacing: Style.spacing
                anchors.horizontalCenter: parent.horizontalCenter

                Repeater {
                    model: ["画笔", "橡皮", "形状", "直线", "清空", "保存截图"]
                    Rectangle {
                        width: 60 * Style.scale
                        height: 30 * Style.scale
                        radius: Style.radiusSmall
                        color: {
                            if (modelData === "画笔" && currentTool === "pen") return Style.primaryColor;
                            if (modelData === "橡皮" && currentTool === "eraser") return Style.primaryColor;
                            if (modelData === "形状" && currentTool === "shape") return Style.primaryColor;
                            if (modelData === "直线" && currentTool === "line") return Style.primaryColor;
                            return mouse.pressed ? "#b0b0b0" : "#d0d0d0";
                        }
                        Text {
                            anchors.centerIn: parent
                            text: modelData
                            font.pixelSize: Style.fontSizeSmall
                            color: (parent.color === Style.primaryColor) ? "white" : Style.textColor
                        }
                        MouseArea {
                            id: mouse
                            anchors.fill: parent
                            onClicked: {
                                switch (modelData) {
                                case "画笔": currentTool = "pen"; break;
                                case "橡皮": currentTool = "eraser"; break;
                                case "形状": currentTool = "shape"; break;
                                case "直线": currentTool = "line"; break;
                                case "清空":
                                    canvas.paths = [];
                                    canvas.requestPaint();
                                    saveToJson();
                                    break;
                                case "保存截图":
                                    var fileName = "whiteboard_" + Date.now() + ".png";
                                    var ok = whiteboardManager.captureItem(canvas, fileName);
                                    if (ok) console.log("截图保存:", fileName);
                                    else console.log("截图失败");
                                    break;
                                }
                            }
                        }
                    }
                }
            }

            Row {
                spacing: Style.spacing
                anchors.horizontalCenter: parent.horizontalCenter

                Rectangle {
                    visible: currentTool === "shape"
                    width: 120 * Style.scale
                    height: 28 * Style.scale
                    radius: Style.radiusSmall
                    color: "white"
                    border.color: Style.borderColor
                    border.width: 1

                    Text {
                        anchors.centerIn: parent
                        text: currentShape
                        font.pixelSize: Style.fontSizeSmall
                        color: Style.textColor
                    }

                    MouseArea {
                        anchors.fill: parent
                        onClicked: shapeMenu.visible = !shapeMenu.visible
                    }

                    Rectangle {
                        id: shapeMenu
                        visible: false
                        anchors.bottom: parent.top
                        anchors.bottomMargin: 2
                        width: parent.width
                        height: 180 * Style.scale
                        color: "white"
                        border.color: Style.borderColor
                        border.width: 1
                        radius: Style.radiusSmall
                        z: 10
                        clip: true

                        ListView {
                            anchors.fill: parent
                            anchors.margins: 2
                            model: ["rect", "square", "circle", "ellipse", "parabola", "hyperbola", "triangle", "trapezoid"]
                            delegate: Rectangle {
                                width: parent.width
                                height: 22 * Style.scale
                                color: mouseShape.containsMouse ? "#e0e0e0" : "transparent"
                                Text {
                                    anchors.centerIn: parent
                                    text: modelData
                                    font.pixelSize: Style.fontSizeSmall
                                    color: Style.textColor
                                }
                                MouseArea {
                                    id: mouseShape
                                    anchors.fill: parent
                                    hoverEnabled: true
                                    onClicked: {
                                        currentShape = modelData;
                                        shapeMenu.visible = false;
                                    }
                                }
                            }
                        }
                    }
                }

                Row {
                    visible: currentTool === "pen" || currentTool === "shape" || currentTool === "line"
                    spacing: 5 * Style.scale
                    Text {
                        text: "笔粗:"
                        font.pixelSize: Style.fontSizeSmall
                        anchors.verticalCenter: parent.verticalCenter
                    }
                    Rectangle {
                        width: 80 * Style.scale
                        height: 6 * Style.scale
                        color: "#ccc"
                        radius: 3 * Style.scale
                        anchors.verticalCenter: parent.verticalCenter
                        Rectangle {
                            width: (penWidth / 20) * parent.width
                            height: parent.height
                            color: Style.primaryColor
                            radius: 3 * Style.scale
                        }
                        MouseArea {
                            anchors.fill: parent
                            onPositionChanged: {
                                if (pressed) {
                                    var val = Math.max(1, Math.min(20, (mouseX / width) * 20));
                                    penWidth = Math.round(val);
                                }
                            }
                        }
                    }
                    Text {
                        text: Math.round(penWidth)
                        font.pixelSize: Style.fontSizeSmall
                        anchors.verticalCenter: parent.verticalCenter
                    }
                }

                Row {
                    visible: currentTool === "eraser"
                    spacing: 5 * Style.scale
                    Text {
                        text: "橡皮:"
                        font.pixelSize: Style.fontSizeSmall
                        anchors.verticalCenter: parent.verticalCenter
                    }
                    Rectangle {
                        width: 80 * Style.scale
                        height: 6 * Style.scale
                        color: "#ccc"
                        radius: 3 * Style.scale
                        anchors.verticalCenter: parent.verticalCenter
                        Rectangle {
                            width: (eraserWidth / 50) * parent.width
                            height: parent.height
                            color: "#ff6b6b"
                            radius: 3 * Style.scale
                        }
                        MouseArea {
                            anchors.fill: parent
                            onPositionChanged: {
                                if (pressed) {
                                    var val = Math.max(5, Math.min(50, (mouseX / width) * 50));
                                    eraserWidth = Math.round(val);
                                }
                            }
                        }
                    }
                    Text {
                        text: Math.round(eraserWidth)
                        font.pixelSize: Style.fontSizeSmall
                        anchors.verticalCenter: parent.verticalCenter
                    }
                }

                Rectangle {
                    width: 30 * Style.scale
                    height: 30 * Style.scale
                    radius: 15 * Style.scale
                    color: penColor
                    border.color: Style.borderColor
                    border.width: 1
                    MouseArea {
                        anchors.fill: parent
                        onClicked: colorPickerVisible = !colorPickerVisible
                    }

                    Rectangle {
                        visible: colorPickerVisible
                        anchors.bottom: parent.top
                        anchors.bottomMargin: 4
                        width: 160 * Style.scale
                        height: 110 * Style.scale
                        color: "white"
                        border.color: Style.borderColor
                        border.width: 1
                        radius: Style.radiusSmall
                        z: 10

                        Grid {
                            anchors.centerIn: parent
                            columns: 5
                            spacing: 4 * Style.scale
                            Repeater {
                                model: ["black", "#e74c3c", "#3498db", "#2ecc71", "#f39c12",
                                        "#9b59b6", "#1abc9c", "#e67e22", "#e84393", "#00b894",
                                        "#6c5ce7", "#fd79a8", "#0984e3", "#fdcb6e", "#00cec9"]
                                Rectangle {
                                    width: 22 * Style.scale
                                    height: 22 * Style.scale
                                    radius: 4 * Style.scale
                                    color: modelData
                                    border.color: penColor === modelData ? "black" : "#ddd"
                                    border.width: 2
                                    MouseArea {
                                        anchors.fill: parent
                                        onClicked: {
                                            penColor = modelData
                                            colorPickerVisible = false
                                        }
                                    }
                                }
                            }
                        }
                    }
                }
            }
        }
    }

    // ---- 函数 ----
    function loadFromJson(jsonArray) {
        canvas.paths = jsonArray
        canvas.requestPaint()
    }

    function saveToJson() {
        var json = JSON.stringify(canvas.paths)
        var ok = whiteboardManager.saveDrawing(courseId, json)
        if (ok) console.log("白板保存成功，路径数:", canvas.paths.length)
        else console.log("白板保存失败")
    }

    Component.onCompleted: {
        console.log("白板加载，courseId:", courseId, "isTeacherMode:", isTeacherMode)
        var json = whiteboardManager.loadDrawing(courseId)
        console.log("加载数据长度:", json.length)
        if (json && json !== "[]") {
            try {
                var data = JSON.parse(json)
                if (data.length > 0) {
                    loadFromJson(data)
                    if (!isTeacherMode) {
                        // 学生端自动显示内容
                        readOnlyMask.visible = false
                    }
                }
            } catch(e) {
                console.log("解析失败:", e)
            }
        }
    }
}
