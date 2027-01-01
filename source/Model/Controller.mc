
using Toybox.Application.Storage;

class Controller{

    hidden var mGame;
    hidden var mUsePar = true;
    hidden var mStartAtPar = true;
    
    var editPar = false;
    var changeHole = false;

    function initialize(game) {
        mGame = game;
        var savedUsePar = Storage.getValue("UsePar");
        if (savedUsePar != null) {
            mUsePar = savedUsePar;
        }
        var savedStartAtPar = Storage.getValue("StartAtPar");
        if (savedStartAtPar != null) {
            mStartAtPar = savedStartAtPar;
        }
    }

    function isParEnabled() {
        return mUsePar;
    }

    function setParEnabled(enabled) {
        mUsePar = enabled;
        if (!mUsePar) {
            editPar = false;
        }
        Storage.setValue("UsePar", mUsePar);
    }

    function isStartAtPar() {
        return mStartAtPar;
    }

    function setStartAtPar(enabled) {
        mStartAtPar = enabled;
        Storage.setValue("StartAtPar", mStartAtPar);
    }

    function getGame(){
        return mGame;
    }

    function parPluss() {
        var hole = mGame.getActiveHole();
        var par = hole.getPar();
        hole.setPar(par + 1);
    }

    function parMinus() {
        var hole = mGame.getActiveHole();
        var par = hole.getPar();

        if(par > 1){
            hole.setPar(par - 1);
        }
    
    }
	
	function addHole(){
		
	}
	
    function parValue() {
        return mGame.getActiveHole().getPar().toString();
    }

    function nextHole() {
        var numberOfHoles = mGame.getCourse().getHoles().size();
        if(currentHole() < numberOfHoles){
            mGame.nextHole();
        }
        else if(currentHole() == numberOfHoles){
            mGame.selectHole(0);
        }
        
    }

    function previousHole() {
        var numberOfHoles = mGame.getCourse().getHoles().size();
        if(currentHole() > 1){
            mGame.previousHole();
        }
        else if(currentHole() == 1){
            mGame.selectHole(numberOfHoles - 1);
        }

    }

    function currentHole() {
        return mGame.getActiveHole().getIndex() + 1;
    }

    function currentHoleThrows() {
        var throws = mGame.getActiveHole().getThrows();

        return throws == null ? "-" : throws.toString();
    }

    function totalThrows() {
        return mGame.totalThrows().toString();
    }

    function totalScore() {
        var score = mGame.totalScore();
        if(score == 0){
            return "E";
        }
        if(score > 0){
            return "+" + score.toString();
        }

        return score.toString();
    }

    function plussOne() {
        var hole = mGame.getActiveHole();
        var throws = hole.getThrows();

        if(throws == null){
            if(mUsePar && mStartAtPar){
                hole.setThrows(hole.getPar());
            }else{
                hole.setThrows(1);
            }
            return true;
        }
        hole.setThrows(throws + 1);
        return true;
    }

    function minusOne() {
        var hole = mGame.getActiveHole();
        var throws = hole.getThrows();
        
        if(throws == null){
            if(mUsePar && mStartAtPar){
                var initial = hole.getPar() > 1 ? hole.getPar() - 1 : 1;
                hole.setThrows(initial);
            }else{
                hole.setThrows(1);
            }
            return true;
        }

        if(throws <= 1){
            return true;
        }

        hole.setThrows(throws - 1);
        return true;
        
    }

    function save() {
        var holes = mGame.getCourse().getHoles();
        var state = new [holes.size()];
        var par = new [holes.size()];
        for(var i = 0; i < holes.size(); i++){
            if(holes[i].isRegistered()){
                state[i] = holes[i].getThrows();
            }else{
                state[i] = 0;
            }
            par[i] = holes[i].getPar();
        }

        Storage.setValue("CurrentGame", state);
        Storage.setValue("Par", par);
        Storage.setValue("UsePar", mUsePar);
        Storage.setValue("StartAtPar", mStartAtPar);
    }

    function newGame() {
        var holes = mGame.getCourse().getHoles();
        for(var i = 0; i < holes.size(); i++){
            holes[i].restart();
        }
        mGame.selectHole(0);
        save();
    }
    
    function createNewCourse(numberOfHoles){
    	mGame.newCourse(numberOfHoles);
    	save();
    }
}