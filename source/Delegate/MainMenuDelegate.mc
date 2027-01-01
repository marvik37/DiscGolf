using Toybox.WatchUi as Ui;

class MainMenuDelegate extends Ui.Menu2InputDelegate{

    hidden var mController;

    function initialize(controller) {
        Menu2InputDelegate.initialize();
        mController = controller;
    }

    function onSelect(item) {
        var id = item.getId();
        if (id.equals("selectHole")) {
            var view = new SelectHoleView(mController);
            Ui.popView(Ui.SLIDE_IMMEDIATE);
            Ui.pushView(view, new SelectHoleDelegate(view, mController), Ui.SLIDE_UP);
        } else if (id.equals("newGame")) {
            mController.newGame();
            Ui.popView(Ui.SLIDE_DOWN);
            Ui.requestUpdate();
        } else if (id.equals("scorecard")) {
            var view = new ScoreCardView(mController);
            Ui.popView(Ui.SLIDE_IMMEDIATE);
            Ui.pushView(view, new ScoreCardDelegate(view, mController), Ui.SLIDE_UP);
        } else if (id.equals("numberOfHoles")) {
            var picker = new SelectNumberOfHolesView(mController);
            Ui.popView(Ui.SLIDE_IMMEDIATE);
            Ui.pushView(picker, new SelectNumberOfHolesDelegate(picker, mController), Ui.SLIDE_UP);
        } else if (id.equals("changePar")) {
            if (mController.isParEnabled()) {
                mController.editPar = true;
            }
            Ui.popView(Ui.SLIDE_DOWN);
            Ui.requestUpdate();
        } else if (id.equals("usePar")) {
            if (item instanceof Ui.ToggleMenuItem) {
                mController.setParEnabled(item.isEnabled());
            }
            Ui.requestUpdate();
        } else if (id.equals("startAtPar")) {
            if (item instanceof Ui.ToggleMenuItem) {
                mController.setStartAtPar(item.isEnabled());
            }
            Ui.requestUpdate();
        }
    }

}