using Toybox.WatchUi as Ui;
using Toybox.System as Sys;
using Toybox.Lang;
using Toybox.Timer;
using Gui;


class DiscGolfDelegate extends Ui.BehaviorDelegate {

    hidden var relatedView;
    hidden var mController;
    hidden var mKeys;
    hidden var timer;
    hidden var enterHoldTriggered = false;

    function initialize(view, controller) {
        BehaviorDelegate.initialize();
        relatedView = view;
        mController = controller;
        mKeys = {};
        timer = new Timer.Timer();
    }

    function onKey(keyEvent) {
        var key = keyEvent.getKey();

        if (key == Ui.KEY_ENTER && enterHoldTriggered) {
            enterHoldTriggered = false;
            return true;
        }

        if (mController.editPar) {
            return editPar(key);
        } else if (mController.changeHole) {
            return setHole(key);
        } else {
            return setThrows(key);
        }
    }

    function onTap(keyEvent) {
        if (mController.editPar) {
            return editParTap(keyEvent);
        } else if (mController.changeHole) {
            return setHoleTap(keyEvent);
        } else {
            return setThrowsTap(keyEvent);
        }
    }

    hidden function setThrowsTap(keyEvent) {
        if (tapUp(keyEvent)) {
            mController.plussOne();
            Ui.requestUpdate();
            return true;
        }
        if (tapDown(keyEvent)) {
            mController.minusOne();
            Ui.requestUpdate();
            return true;
        }
        return false;
    }

    hidden function setHoleTap(keyEvent) {
        if (tapUp(keyEvent)) {
            mController.nextHole();
            Ui.requestUpdate();
            return true;
        }
        if (tapDown(keyEvent)) {
            mController.previousHole();
            Ui.requestUpdate();
            return true;
        }
        return false;
    }

    hidden function editParTap(keyEvent) {
        if (tapUp(keyEvent)) {
            mController.parPluss();
            Ui.requestUpdate();
            return true;
        }
        if (tapDown(keyEvent)) {
            mController.parMinus();
            Ui.requestUpdate();
            return true;
        }
        return false;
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

    hidden function setHole(key) {
        switch (key) {
            case Ui.KEY_UP:
                mController.nextHole();
                break;
            case Ui.KEY_DOWN:
                mController.previousHole();
                break;
            case Ui.KEY_ENTER:
            case Ui.KEY_ESC:
                mController.changeHole = false;
                break;
            default:
                return false;
        }
        Ui.requestUpdate();
        return true;
    }

    hidden function setThrows(key) {
        switch (key) {
            case Ui.KEY_UP:
                mController.plussOne();
                Ui.requestUpdate();
                return true;
            case Ui.KEY_DOWN:
                mController.minusOne();
                Ui.requestUpdate();
                return true;
            case Ui.KEY_ENTER:
                mController.nextHole();
                Ui.requestUpdate();
                return true;
            default:
                return false;
        }
    }

    function onSwipe(swipeEvent) {
        var dir = swipeEvent.getDirection();
        if (dir == Ui.SWIPE_LEFT) {
            mController.nextHole();
            Ui.requestUpdate();
            return true;
        } else if (dir == Ui.SWIPE_RIGHT) {
            mController.previousHole();
            Ui.requestUpdate();
            return true;
        }
        return false;
    }

    hidden function editPar(key) {
        switch (key) {
            case Ui.KEY_UP:
                mController.parPluss();
                break;
            case Ui.KEY_DOWN:
                mController.parMinus();
                break;
            case Ui.KEY_ENTER:
            case Ui.KEY_ESC:
                mController.editPar = false;
                break;
            default:
                return false;
        }
        Ui.requestUpdate();
        return true;
    }

    function onMenu() {
        mController.editPar = false;
        mController.changeHole = false;
        pushMenu();
        return true;
    }

    function onHold(evt) {
        return onMenu();
    }

    function pushMenu() {
        var menu = new Ui.Menu2({:title=>"Menu"});
        menu.addItem(new Ui.MenuItem("Select hole", null, "selectHole", null));
        if (mController.isParEnabled()) {
            menu.addItem(new Ui.MenuItem("Edit Par", null, "changePar", null));
        }
        menu.addItem(new Ui.MenuItem("Number of holes", null, "numberOfHoles", null));
        menu.addItem(new Ui.MenuItem("New game", null, "newGame", null));
        menu.addItem(new Ui.MenuItem("Scorecard", null, "scorecard", null));
        menu.addItem(new Ui.ToggleMenuItem("Use Par", {:enabled=>"On", :disabled=>"Off"}, "usePar", mController.isParEnabled(), null));
        menu.addItem(new Ui.ToggleMenuItem("Start at Par", {:enabled=>"Starts at par", :disabled=>"Starts at 1"}, "startAtPar", mController.isStartAtPar(), null));
        Ui.pushView(menu, new MainMenuDelegate(mController), Ui.SLIDE_UP);
    }

    function onBack() {
        mController.save();
        return false;
    }

    function onKeyPressed(evt) {
        var key = evt.getKey();
        mKeys[key] = Sys.getTimer();

        if (key == Ui.KEY_ENTER) {
            enterHoldTriggered = false;
            timer.stop();
            timer.start(method(:changeHole), 800, false);
        }
        return false;
    }

    function changeHole() {
        if (mKeys.hasKey(Ui.KEY_ENTER) && mKeys[Ui.KEY_ENTER] != null) {
            enterHoldTriggered = true;
            mController.changeHole = true;
            Ui.requestUpdate();
        }
    }

    function onKeyReleased(evt) {
        var key = evt.getKey();

        if (key == Ui.KEY_ENTER) {
            timer.stop();
        }

        if (mKeys.hasKey(key) && mKeys[key] != null) {
            mKeys[key] = null;
        }
        return false;
    }

}
