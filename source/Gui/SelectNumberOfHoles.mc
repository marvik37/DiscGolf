module Gui{
	class SelectNumberOfHoles extends CommonGui{
		
		var tapBoxUp;
        var tapBoxDown;
		
		hidden var numberPos;
        hidden var arrowPos;
		hidden var numberOfHoles;
		
		function initialize(dc, controller){
			CommonGui.initialize(dc, controller);
			numberPos = [ width/2, height/2 ];
			
			tapBoxUp = [numberPos[0] - 25, numberPos[1] - 75];
			tapBoxDown = [numberPos[0] - 25, numberPos[1] + 25];
			
			numberOfHoles = controller.getGame().getCourse().getNumberOfHoles();
		}
		
		
		function setNumberOfHoles(n){
			numberOfHoles = n;
		}
		
		function getNumberOfHoles(){
			return numberOfHoles;
		}
		
		function update(dc){
			if (dc != null) {
				mDc = dc;
			}
			setColor();
			updateNumber();
		}
		
		hidden function updateNumber(){
			drawArrows();
			drawNumber();
		}
		
		hidden function drawNumber(){
			StaticGui.drawText(mDc, numberOfHoles.toString(), numberPos, LARGE_FONT, CENTER_TEXT);
		}
		
		hidden function drawArrows() {
            if (mDc != null) {
                var pos = [numberPos[0] - 15, numberPos[1] - 10];
                var up = [
                    [UP_ARROW[0][0] + pos[0], UP_ARROW[0][1] + pos[1] - 50],
                    [UP_ARROW[1][0] + pos[0], UP_ARROW[1][1] + pos[1] - 50],
                    [UP_ARROW[2][0] + pos[0], UP_ARROW[2][1] + pos[1] - 50]
                ];
                var down = [
                    [DOWN_ARROW[0][0] + pos[0], DOWN_ARROW[0][1] + pos[1] + 50],
                    [DOWN_ARROW[1][0] + pos[0], DOWN_ARROW[1][1] + pos[1] + 50],
                    [DOWN_ARROW[2][0] + pos[0], DOWN_ARROW[2][1] + pos[1] + 50]
                ];

                mDc.fillPolygon(up);
                mDc.fillPolygon(down);
            }
        }
		
	}
}