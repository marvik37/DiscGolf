using Toybox.Graphics as Gfx;
using Toybox.System as Sys;
using Toybox.Application as App;


module Gui{

    

    class MainGui extends CommonGui{

       


        var tapBoxUp;
        var tapBoxDown;

        hidden var parValuePos;
        hidden var time;
        hidden var timePos;
        hidden var parSection;
        hidden var totalSection;
        hidden var scoreSection;
        hidden var scoreValueSection;
        hidden var arrowPos;
        
        hidden var upSectionLine;
        hidden var midSectionLine;

        function initialize(dc, mController) {
            CommonGui.initialize(dc, mController);
            Sys.println(height);

            time = App.getApp().time;
            timePos = [width/2, height/20];
            
            parSection = [(width/4) * 3, (height/3)];
            parValuePos = setParPos(version);

            totalSection = [(width/4) * 3, (height/5)*3];

            scoreSection = [width/4, height/3];
            scoreValueSection = [width/5 , (height/5) * 3];

            arrowPos = [(width/3) , (height / 5) * 3 ];
            tapBoxDown = [width/3 - 10, (height/5) *3 + 10];
            tapBoxUp = [width/3 - 10, (height/5) *3 - 40];

            upSectionLine = height/4;
            midSectionLine = width/2;
        }

       

        hidden function setParPos(version) {
            var pos = [parSection[0], parSection[1]];
            switch (version){
                case Medium:
                    pos[1] += Gfx.getFontHeight(MEDIUM_FONT);
                    break;
                case Small:
                    pos[1] += Gfx.getFontHeight(SMALL_FONT);
                    break;
                default:
                    pos[1] += Gfx.getFontHeight(TINY_FONT);
                    break;
            }
            return pos;
        }

        
        
        function loadLayout(dc) {
            if (dc != null) {
                mDc = dc;
            }
            setColor();
            setLayout();
        }

        

        function setLayout() {
            drawLines();
            drawArrows();   
            drawLabels();
        }

        hidden function drawLines() {
            if (mDc != null) {
                mDc.drawLine(0, upSectionLine, width, upSectionLine);
                mDc.drawLine(midSectionLine, upSectionLine, midSectionLine, height);
            }
        }

        function updateText(dc){
            if (dc != null) {
                mDc = dc;
            }
            drawTime();
            score(mController.currentHoleThrows());
            totalThrows(mController.totalThrows(), mController.totalScore());
            topText("Hole " + mController.currentHole().toString());
            parValue();
        }

        hidden function drawTime() {
            var pos = timePos;
            time.start();
            if(version == MediumBig){
                StaticGui.drawText(mDc, time.now(), pos, XTINY_FONT, CENTER_TEXT);
            }else if(version == Big){
            	StaticGui.drawText(mDc, time.now(), pos, TINY_FONT, CENTER_TEXT);
            }
            else {
                StaticGui.drawText(mDc, time.now(), pos, SMALL_FONT, CENTER_TEXT);
            }
        }

        hidden function parValue() {
            if (!mController.isParEnabled()) {
                return;
            }
            //Edit par box
            var font = TINY_FONT;
            if (version == Medium) {
                font = MEDIUM_FONT;
            } else if (version == Small) {
                font = SMALL_FONT;
            }
            if (mController.editPar) {
                editParValue(font);
            } else {
                holePar(mController.parValue(), font);
            }
        }

        hidden function editParValue(font) {
            if (mDc != null) {
                var size = Gfx.getFontHeight(font);
                mDc.fillRectangle(parValuePos[0] - (size/2), parValuePos[1] - (size/2), size, size);
                frontColor(StaticGui.getWhiteColor());
                holePar(mController.parValue(), font);
                frontColor(StaticGui.getBlackColor());
            }
        }

        hidden function topText(text) {
            if (mDc != null) {
                var pos = [width/2, height/6];
                if (mController.changeHole) {
                    var boxW = mDc.getTextWidthInPixels(text, LARGE_FONT) + 16;
                    var boxH = Gfx.getFontHeight(LARGE_FONT);
                    mDc.fillRectangle(pos[0] - (boxW / 2), pos[1] - (boxH / 2), boxW, boxH);
                    frontColor(StaticGui.getWhiteColor());
                } else {
                    frontColor(StaticGui.getBlackColor());
                }
                StaticGui.drawText(mDc, text, pos, LARGE_FONT, CENTER_TEXT);
                frontColor(StaticGui.getBlackColor());
            }
        }

        

        hidden function scoreText() {
            var pos = scoreSection;
            StaticGui.drawText(mDc, "Shots", pos, MEDIUM_FONT, CENTER_TEXT);
        }

        hidden function score(score) {
            var pos = scoreValueSection;
            StaticGui.drawText(mDc, score, pos, LARGE_FONT, CENTER_TEXT);
        }

        hidden function totalThrows(throws, score) {
            if (!mController.isParEnabled()) {
                var noParPos = [totalSection[0], scoreValueSection[1]];
                StaticGui.drawText(mDc, throws, noParPos, LARGE_FONT, CENTER_TEXT);
                return;
            }
            var pos = [totalSection[0], totalSection[1]];
            pos[1] += Gfx.getFontHeight(MEDIUM_FONT)+5;
            var text = score + "(" + throws + ")";
            var version = getVersion();
            switch(version){
            	case Big:
                case MediumBig:
                    var length = text.length();
                    if(length > 5){
                        pos[0] = pos[0] - (5*(length-5));
                        StaticGui.drawText(mDc, text, pos, SMALL_FONT, CENTER_TEXT);
                    }else{
                        StaticGui.drawText(mDc, text, pos, SMALL_FONT, CENTER_TEXT);
                    }
                    break;
                default:
                    StaticGui.drawText(mDc, text, pos, LARGE_FONT, CENTER_TEXT);
                    break;
            }
        }

        hidden function totalText() {
            var pos = mController.isParEnabled() ? totalSection : parSection;
            StaticGui.drawText(mDc, "Total", pos, MEDIUM_FONT, CENTER_TEXT);
        }

        hidden function parText() {
            var pos = parSection;
            if (version == Medium) {
                StaticGui.drawText(mDc, "Par", pos, MEDIUM_FONT, CENTER_TEXT);
            } else {
                StaticGui.drawText(mDc, "Par", pos, SMALL_FONT, CENTER_TEXT);
            }
        }

        hidden function holePar(par, font) {
            StaticGui.drawText(mDc, par, parValuePos, font, CENTER_TEXT);
        }

        hidden function drawLabels(){
            scoreText();
            totalText();
            if (mController.isParEnabled()) {
                parText();
            }
        }

        hidden function drawArrows() {
            if (mDc != null) {
                var pos = arrowPos;
                var up = [
                    [UP_ARROW[0][0] + pos[0], UP_ARROW[0][1] + pos[1] - 15],
                    [UP_ARROW[1][0] + pos[0], UP_ARROW[1][1] + pos[1] - 15],
                    [UP_ARROW[2][0] + pos[0], UP_ARROW[2][1] + pos[1] - 15]
                ];
                var down = [
                    [DOWN_ARROW[0][0] + pos[0], DOWN_ARROW[0][1] + pos[1] + 15],
                    [DOWN_ARROW[1][0] + pos[0], DOWN_ARROW[1][1] + pos[1] + 15],
                    [DOWN_ARROW[2][0] + pos[0], DOWN_ARROW[2][1] + pos[1] + 15]
                ];

                mDc.fillPolygon(up);
                mDc.fillPolygon(down);
            }
        }
    }
}