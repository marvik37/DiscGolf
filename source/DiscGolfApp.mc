using Toybox.Application;
using Toybox.Application.Storage;
using Toybox.WatchUi;

class DiscGolfApp extends Application.AppBase {

    hidden var game;
    hidden var controller;

    var time;

    function initialize() {
        AppBase.initialize();
        time = new Time();
    }

    // onStart() is called on application start up
    function onStart(state) {
        var course = new Course(getLastGame(), getCourse());
        game = new Game(course);
        controller = new Controller(game);
    }

    // onStop() is called when your application is exiting
    function onStop(state) {
        if (time != null) {
            time.stop();
        }
        if (controller != null) {
            controller.save();
        }
    }

    // Return the initial view of your application here
    function getInitialView() {
        var view = new DiscGolfView( controller);
        return [ view, new DiscGolfDelegate(view, controller) ];
    }

    function getLastGame(){
        return Storage.getValue("CurrentGame");
    }

    function getCourse() {
        return Storage.getValue("Par");
    }

}
