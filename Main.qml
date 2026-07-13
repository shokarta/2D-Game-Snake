import QtQuick
import QtQuick.Controls


ApplicationWindow {
    id: mainWindow
    width: 640
    height: 640
    visible: true
    color: snakeAlive ? "white" : "red";
    title: qsTr("Snake test")

    property int cols: 50
    property int rows: 50
    property double length: Math.min(mainWindow.height, mainWindow.width) / Math.min(cols, rows)
    property int arrowPressed: 0
    onArrowPressedChanged: if (startTime === 0) { startTime = Date.now(); }
    property bool arrowBlocked: false

    property int startCol: Math.floor(Math.random()*cols)
    property int startRow: Math.floor(Math.random()*rows)
    property real startTime: 0
    onStartTimeChanged: populateFood()

    property variant path: [[startRow, startCol]]
    property variant food: []

    property bool snakeAlive: true

    function collisionCheck(lastCol, lastRow) {
        for (let i = 0; i < path.length-2; i++) {
            if (lastCol === path[i][0] && lastRow === path[i][1]) { console.log ("i: " + i + " // " + lastCol + "=" + path[i][0] + " // " + lastRow + "=" + path[i][1]); return true; }
        }
        return false;
    }

    function populateFood() {
        var testCol = Math.floor(Math.random()*cols);
        var testRow = Math.floor(Math.random()*rows);

        for (let i = 0; i < path.length; i++) {
            if (testCol === path[i][0] && testRow === path[i][1]) { populateFood(); }
        }

        food.push([testCol, testRow]);
        if (food.length > 1) { food.shift(); }  // delete the previous food
        //for (let j = 0; j < food.length; j++) {
        //    console.log("food at: " + food[j][0] + " // " + food[j][1]);
        //}
        foodCanvas.requestPaint();
    }

    Item {
        id: item
        focus: true
        Keys.onPressed: event => {
                            if (!arrowBlocked) {
                                if (event.key === Qt.Key_Up || event.key === Qt.Key_Left || event.key === Qt.Key_Down || event.key === Qt.Key_Right) {
                                    switch(event.key) {
                                        case Qt.Key_Up:
                                            if (arrowPressed === 0 || arrowPressed !== 3) { arrowPressed = 1; arrowBlocked = true; }
                                        break;
                                        case Qt.Key_Left:
                                            if (arrowPressed === 0 || arrowPressed !== 4) { arrowPressed = 2; arrowBlocked = true; }
                                        break;
                                        case Qt.Key_Down:
                                            if (arrowPressed === 0 || arrowPressed !== 1) { arrowPressed = 3; arrowBlocked = true; }
                                        break;
                                        case Qt.Key_Right:
                                            if (arrowPressed === 0 || arrowPressed !== 2) { arrowPressed = 4; arrowBlocked = true; }
                                        break;
                                    }
                                    if (snakeAlive) { timer.start(); }
                                }
                                else if (event.key === Qt.Key_Space) {
                                    if (snakeAlive) { timer.running = !timer.running; }
                                }
                            }
                        }

    }

    Canvas {
        id: snakeCanvas
        anchors.fill: parent

        onPaint: {
            var context = getContext("2d");

            // Reset
            context.reset();

            // Shape
            context.beginPath();
            context.moveTo(mainWindow.width / cols * path[0][0] + (mainWindow.width / cols / 2), mainWindow.height / rows * path[0][1] + (mainWindow.height / rows / 2));

            for (let i = 0; i < path.length; i++) {
                if (i > 0) {

                    context.lineTo(mainWindow.width / cols * path[i][0] + (mainWindow.width / cols / 2),
                                   mainWindow.height / rows * path[i][1] + (mainWindow.height / rows / 2));

                    // chova se dost podivne, ale nejak to funguje -- SHOKARTA: stred radiusu nemuzu dat od pulky kostky, ale od jejiho rohu... tzn podle toho kam se toci to vypocitat :(
                    //context.arcTo(mainWindow.width / cols * path[i-1][0] + (mainWindow.width / cols / 2),
                    //              mainWindow.height / rows * path[i-1][1] + (mainWindow.height / rows / 2),
                    //              mainWindow.width / cols * path[i][0] + (mainWindow.width / cols / 2),
                    //              mainWindow.height / rows * path[i][1] + (mainWindow.height / rows / 2),
                    //              5);
                }
            }

            // Line
            context.lineWidth = mainWindow.height / 75;
            context.strokeStyle = "black";

            context.stroke();

        }
    }

    Canvas {
        id: foodCanvas
        anchors.fill: parent

        onPaint: {
            var context = getContext("2d");

            // Reset
            context.reset();

            // Shape
            //context.beginPath();

            for (let i = 0; i < food.length; i++) {
                context.arc(mainWindow.width / cols * food[i][0] + (mainWindow.width / cols / 2),
                            mainWindow.height / rows * food[i][1] + (mainWindow.height / rows / 2),
                            7,
                            0,
                            2 * Math.PI);
            }

            // Line
            //context.lineWidth = mainWindow.height / 175;
            context.fillStyle = "blue";

            context.fill();

        }
    }


    Timer {
        id: timer
        interval: 1000
        property real speedRatio: 25

        running: false
        repeat: true
        triggeredOnStart: true
        onTriggered: {

            var lastCol = path[path.length-1][0];
            var lastRow = path[path.length-1][1];

            // keep specific length unless eaten
            if (path.length > 5) {

                if (lastCol === food[0][0] && lastRow === food[0][1]) {
                    populateFood();
                }
                else {
                    path.shift();
                }
            }

            switch(arrowPressed) {
                case 1:
                    path.push([lastCol, lastRow - 1]);
                    break;
                case 2:
                    path.push([lastCol - 1, lastRow]);
                    break;
                case 3:
                    path.push([lastCol, lastRow + 1]);
                    break;
                case 4:
                    path.push([lastCol + 1, lastRow]);
                    break;
            }

            // debug path
            //for (let i = 0; i < path.length; i++) {
            //    console.log(i + ": " + path[i][0] + " // " + path[i][1])
            //}
            //console.log("-------------------");

            snakeCanvas.requestPaint();
            foodCanvas.requestPaint();

            if (lastCol === 0 || lastCol === cols+1 || lastRow === 0 || lastRow === rows+1 || collisionCheck(path[path.length-1][0], path[path.length-1][1])) {
                snakeAlive = false;
                timer.stop();
            }

            timer.interval = Math.max(100, 1000 - Math.floor((Date.now() - startTime) / 1000) * speedRatio);

            arrowBlocked = false;

        }
    }


}
