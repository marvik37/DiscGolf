using Toybox.WatchUi as Ui;

class ScoreCardDelegate extends Ui.BehaviorDelegate{

    hidden var relatedView;
    hidden var mController;

    function initialize(view, controller) {
        BehaviorDelegate.initialize();
        relatedView = view;
        mController = controller;
    }

    function onKey(keyEvent) {
        var key = keyEvent.getKey();

        switch (key) {
            case Ui.KEY_UP:
                relatedView.previousPage();
                Ui.requestUpdate();
                return true;
            case Ui.KEY_DOWN:
                relatedView.nextPage();
                Ui.requestUpdate();
                return true;
            default:
                return false;
        }
    }

    function onTap(clickEvent) {
        relatedView.nextPage();
        Ui.requestUpdate();
        return true;
    }
}