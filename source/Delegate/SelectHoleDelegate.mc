using Toybox.WatchUi as Ui;

class SelectHoleDelegate extends Ui.BehaviorDelegate{

    hidden var mController;
    hidden var currentHole;
    hidden var relatedView;

    function initialize(view, controller) {
        BehaviorDelegate.initialize();
        relatedView = view;
        mController = controller;
        currentHole = controller.currentHole();
    }

    function onKey(keyEvent) {
        var key = keyEvent.getKey();

        switch (key) {
            case Ui.KEY_UP:
                mController.previousHole();
                Ui.requestUpdate();
                return true;
            case Ui.KEY_DOWN:
                mController.nextHole();
                Ui.requestUpdate();
                return true;
            case Ui.KEY_ENTER:
                Ui.popView(Ui.SLIDE_IMMEDIATE);
                return true;
            default:
                return false;
        }
    }

    function onBack() {
        mController.getGame().selectHole(currentHole - 1);
        return false;
    }

    function onTap(clickEvent) {
        if (relatedView == null || relatedView.lineUp == null || relatedView.lineDown == null) {
            return false;
        }
        var coordinate = clickEvent.getCoordinates();
        var upRow = relatedView.lineUp;
        var downRow = relatedView.lineDown;

        if (coordinate[1] < upRow[1]) {
            mController.previousHole();
            Ui.requestUpdate();
        } else if (coordinate[1] > downRow[1]) {
            mController.nextHole();
            Ui.requestUpdate();
        } else {
            Ui.popView(Ui.SLIDE_IMMEDIATE);
        }
        return true;
    }

    function onSwipe(evt) {
        var dir = evt.getDirection();
        switch (dir) {
            case Ui.SWIPE_UP:
                mController.nextHole();
                Ui.requestUpdate();
                return true;
            case Ui.SWIPE_DOWN:
                mController.previousHole();
                Ui.requestUpdate();
                return true;
            default:
                return false;
        }
    }
    
}