using Toybox.WatchUi as Ui;
using Gui;

class SelectNumberOfHolesDelegate extends Ui.BehaviorDelegate {

    hidden var mController;
    hidden var relatedView;

    function initialize(view, controller) {
        BehaviorDelegate.initialize();
        relatedView = view;
        mController = controller;
    }

    function onBack() {
        Ui.popView(Ui.SLIDE_IMMEDIATE);
        return true;
    }

    function onKey(keyEvent) {
        var key = keyEvent.getKey();

        switch (key) {
            case Ui.KEY_UP:
                relatedView.addHole();
                Ui.requestUpdate();
                return true;
            case Ui.KEY_DOWN:
                relatedView.removeHole();
                Ui.requestUpdate();
                return true;
            case Ui.KEY_ENTER:
                relatedView.setHole();
                Ui.popView(Ui.SLIDE_IMMEDIATE);
                return true;
            default:
                return false;
        }
    }

    function onTap(keyEvent) {
        if (tapUp(keyEvent)) {
            relatedView.addHole();
            Ui.requestUpdate();
            return true;
        }
        if (tapDown(keyEvent)) {
            relatedView.removeHole();
            Ui.requestUpdate();
            return true;
        }
        relatedView.setHole();
        Ui.popView(Ui.SLIDE_IMMEDIATE);
        return true;
    }

    hidden function tapDown(keyEvent) {
        if (relatedView == null || relatedView.gui == null) {
            return false;
        }
        var coordinates = keyEvent.getCoordinates();
        var tapDown = relatedView.gui.tapBoxDown;

        return coordinates[0] > tapDown[0] && coordinates[0] < tapDown[0] + Gui.TAP_BOX_WIDTH
            && coordinates[1] > tapDown[1] && coordinates[1] < tapDown[1] + Gui.TAP_BOX_HEIGHT;
    }

    hidden function tapUp(keyEvent) {
        if (relatedView == null || relatedView.gui == null) {
            return false;
        }
        var coordinates = keyEvent.getCoordinates();
        var tapUp = relatedView.gui.tapBoxUp;

        return coordinates[0] > tapUp[0] && coordinates[0] < tapUp[0] + Gui.TAP_BOX_WIDTH
            && coordinates[1] > tapUp[1] && coordinates[1] < tapUp[1] + Gui.TAP_BOX_HEIGHT;
    }

}