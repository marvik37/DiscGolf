
class Course{

    hidden var mHoles;
    hidden var numberOfHoles;

    function initialize(state, par){
        if(state == null || state.size() == 0){
            setUpCourse(par);
        }else{
            lastCourse(state, par);
        }
        
    }
	
	function getNumberOfHoles(){
		return numberOfHoles;
	}
	
    function lastCourse(state, par) {
        mHoles = new [state.size()];
       	numberOfHoles = mHoles.size();
        for(var i = 0; i < mHoles.size(); i++){
            var hole = new Hole(i);
            if(state[i] != null && state[i] != 0){
                hole.setThrows(state[i]);
            }
            mHoles[i] = hole;

            if(par != null && i < par.size() && par[i] != null){
                mHoles[i].setPar(par[i]);
            }
        }
    }

    hidden function setUpCourse(par) {
    	if(par == null || par.size() == 0){
    		mHoles = new [18];
    		numberOfHoles = mHoles.size();
	        for(var i = 0; i < mHoles.size(); i++){
	            mHoles[i] = new Hole(i);
	        }
    	}else{
    		numberOfHoles = par.size();
    		mHoles = new [numberOfHoles];
    		
    		for(var i = 0; i < numberOfHoles; i++){
    			mHoles[i] = new Hole(i);
    			if(par[i] != null){
    				mHoles[i].setPar(par[i]);
    			}
    		}
    	}
    
        
    }
    
    function createCourse(holes){
    	var keepScore = mHoles;
    	numberOfHoles = holes;
    	mHoles = new [numberOfHoles];
        for(var i = 0; i < mHoles.size(); i++){
            mHoles[i] = new Hole(i);
            if(keepScore != null && keepScore.size() > i){
            	mHoles[i].setPar(keepScore[i].getPar());
            	if(keepScore[i].isRegistered()){
            		mHoles[i].setThrows(keepScore[i].getThrows());
            	}
            }
        }
    }

    function getHoles(){
        return mHoles;
    }
}