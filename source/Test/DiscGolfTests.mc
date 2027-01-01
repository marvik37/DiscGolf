using Toybox.Application.Storage;
using Toybox.Test;

(:test)
function testDefaultCourseSetup(logger) {
    var course = new Course(null, null);
    Test.assertEqual(course.getNumberOfHoles(), 18);
    var holes = course.getHoles();
    Test.assertEqual(holes.size(), 18);
    Test.assertEqual(holes[0].getPar(), 3);
    Test.assertEqual(holes[0].isRegistered(), false);
    Test.assert(holes[0].getThrows() == null);
    return true;
}

(:test)
function testEmptyStateArrayFallback(logger) {
    var course = new Course([], []);
    Test.assertEqual(course.getNumberOfHoles(), 18);
    Test.assertEqual(course.getHoles().size(), 18);
    return true;
}

(:test)
function testRestoreCourseWithMismatchedParLength(logger) {
    var course = new Course([2, 0, 4], [4]);
    var holes = course.getHoles();
    Test.assertEqual(holes.size(), 3);

    Test.assertEqual(holes[0].isRegistered(), true);
    Test.assertEqual(holes[0].getThrows(), 2);
    Test.assertEqual(holes[0].getPar(), 4);

    Test.assertEqual(holes[1].isRegistered(), false);
    Test.assert(holes[1].getThrows() == null);
    Test.assertEqual(holes[1].getPar(), 3);

    Test.assertEqual(holes[2].isRegistered(), true);
    Test.assertEqual(holes[2].getThrows(), 4);
    Test.assertEqual(holes[2].getPar(), 3);
    return true;
}

(:test)
function testHoleScoringAndRestart(logger) {
    var hole = new Hole(0);
    hole.setPar(4);
    hole.setThrows(3);
    Test.assertEqual(hole.isRegistered(), true);
    Test.assertEqual(hole.score(), -1);

    hole.setThrows(4);
    Test.assertEqual(hole.score(), 0);

    hole.setThrows(6);
    Test.assertEqual(hole.score(), 2);

    hole.restart();
    Test.assertEqual(hole.isRegistered(), false);
    Test.assert(hole.getThrows() == null);
    Test.assertEqual(hole.getPar(), 4);
    return true;
}

(:test)
function testControllerThrowsAndScoreFormatting(logger) {
    Storage.deleteValue("UsePar");
    Storage.deleteValue("StartAtPar");
    var course = new Course(null, null);
    var game = new Game(course);
    var ctrl = new Controller(game);

    Test.assertEqual(ctrl.currentHole(), 1);
    Test.assertEqual(ctrl.currentHoleThrows(), "-");
    Test.assertEqual(ctrl.totalThrows(), "0");
    Test.assertEqual(ctrl.totalScore(), "E");

    // First plus sets throws to par (3)
    ctrl.plussOne();
    Test.assertEqual(ctrl.currentHoleThrows(), "3");
    Test.assertEqual(ctrl.totalScore(), "E");

    // Second plus sets throws to 4 (+1)
    ctrl.plussOne();
    Test.assertEqual(ctrl.currentHoleThrows(), "4");
    Test.assertEqual(ctrl.totalThrows(), "4");
    Test.assertEqual(ctrl.totalScore(), "+1");

    // Move to hole 2 and press minus on unregistered hole -> par - 1 = 2 (total E)
    ctrl.nextHole();
    ctrl.minusOne();
    Test.assertEqual(ctrl.currentHoleThrows(), "2");
    Test.assertEqual(ctrl.totalThrows(), "6");
    Test.assertEqual(ctrl.totalScore(), "E");

    // Minus again -> 1 (total -1), and minus again stays at 1
    ctrl.minusOne();
    Test.assertEqual(ctrl.currentHoleThrows(), "1");
    Test.assertEqual(ctrl.totalScore(), "-1");
    ctrl.minusOne();
    Test.assertEqual(ctrl.currentHoleThrows(), "1");

    // Par 1 hole: minus on unregistered hole should clamp to 1, never 0
    ctrl.nextHole();
    ctrl.parMinus();
    ctrl.parMinus();
    Test.assertEqual(ctrl.parValue(), "1");
    ctrl.minusOne();
    Test.assertEqual(ctrl.currentHoleThrows(), "1");
    return true;
}

(:test)
function testControllerHoleNavigationWrapAround(logger) {
    var course = new Course(null, null);
    var game = new Game(course);
    var ctrl = new Controller(game);

    Test.assertEqual(ctrl.currentHole(), 1);
    ctrl.previousHole();
    Test.assertEqual(ctrl.currentHole(), 18);
    ctrl.nextHole();
    Test.assertEqual(ctrl.currentHole(), 1);
    return true;
}

(:test)
function testControllerParEditing(logger) {
    var course = new Course(null, null);
    var game = new Game(course);
    var ctrl = new Controller(game);

    Test.assertEqual(ctrl.parValue(), "3");
    ctrl.parPluss();
    Test.assertEqual(ctrl.parValue(), "4");
    ctrl.parMinus();
    ctrl.parMinus();
    ctrl.parMinus();
    ctrl.parMinus(); // Should clamp at 1
    Test.assertEqual(ctrl.parValue(), "1");
    return true;
}

(:test)
function testChangeNumberOfHolesRebindsActiveHole(logger) {
    Storage.deleteValue("UsePar");
    Storage.deleteValue("StartAtPar");
    var course = new Course(null, null);
    var game = new Game(course);
    var ctrl = new Controller(game);

    // Edit par on unplayed hole 2 and record score on hole 1
    ctrl.plussOne(); // Hole 1 = 3
    ctrl.nextHole();
    ctrl.parPluss(); // Hole 2 par = 4 (unplayed)
    ctrl.previousHole(); // Back on hole 1 (index 0)

    // Shrink course to 9 holes while on hole 1
    ctrl.createNewCourse(9);
    Test.assertEqual(game.getCourse().getNumberOfHoles(), 9);
    Test.assertEqual(ctrl.currentHole(), 1);

    // Recording another throw on activeHole must update the new course's hole 1
    ctrl.plussOne(); // Hole 1 = 4
    Test.assertEqual(ctrl.currentHoleThrows(), "4");
    Test.assertEqual(ctrl.totalThrows(), "4");

    // Par on unplayed hole 2 must also be preserved
    ctrl.nextHole();
    Test.assertEqual(ctrl.parValue(), "4");

    // Shrinking while on hole 9 to 5 holes must clamp activeHole to hole 5
    game.selectHole(8);
    Test.assertEqual(ctrl.currentHole(), 9);
    ctrl.createNewCourse(5);
    Test.assertEqual(ctrl.currentHole(), 5);
    return true;
}

(:test)
function testNewGameResetsAllHolesAndSelectsHole1(logger) {
    Storage.deleteValue("UsePar");
    Storage.deleteValue("StartAtPar");
    var course = new Course(null, null);
    var game = new Game(course);
    var ctrl = new Controller(game);

    ctrl.plussOne();
    ctrl.nextHole();
    ctrl.plussOne();
    ctrl.plussOne();
    Test.assertEqual(ctrl.totalThrows(), "7");

    ctrl.newGame();
    Test.assertEqual(ctrl.currentHole(), 1);
    Test.assertEqual(ctrl.currentHoleThrows(), "-");
    Test.assertEqual(ctrl.totalThrows(), "0");
    Test.assertEqual(ctrl.totalScore(), "E");
    return true;
}

(:test)
function testSaveAndRestoreFromStorage(logger) {
    Storage.deleteValue("UsePar");
    Storage.deleteValue("StartAtPar");
    var course = new Course(null, null);
    var game = new Game(course);
    var ctrl = new Controller(game);

    ctrl.createNewCourse(9);
    ctrl.parPluss(); // Hole 1 par 4
    ctrl.plussOne(); // Hole 1 throws 4
    ctrl.nextHole();
    ctrl.minusOne(); // Hole 2 throws 2 (par 3)
    ctrl.save();

    var restoredCourse = new Course(Storage.getValue("CurrentGame"), Storage.getValue("Par"));
    var restoredGame = new Game(restoredCourse);
    var restoredCtrl = new Controller(restoredGame);

    Test.assertEqual(restoredCourse.getNumberOfHoles(), 9);
    Test.assertEqual(restoredCtrl.totalThrows(), "6");
    Test.assertEqual(restoredCtrl.totalScore(), "-1");
    // First unregistered hole should be hole 3
    Test.assertEqual(restoredCtrl.currentHole(), 3);
    return true;
}

(:test)
function testStartAtOneSetting(logger) {
    Storage.deleteValue("UsePar");
    Storage.deleteValue("StartAtPar");
    var course = new Course(null, null);
    var game = new Game(course);
    var ctrl = new Controller(game);

    Test.assertEqual(ctrl.isParEnabled(), true);
    Test.assertEqual(ctrl.isStartAtPar(), true);

    ctrl.setStartAtPar(false);
    Test.assertEqual(ctrl.isStartAtPar(), false);

    // Pressing up on unregistered hole starts at 1, then increments normally
    ctrl.plussOne();
    Test.assertEqual(ctrl.currentHoleThrows(), "1");
    ctrl.plussOne();
    Test.assertEqual(ctrl.currentHoleThrows(), "2");

    // Pressing down on unregistered hole also starts at 1
    ctrl.nextHole();
    ctrl.minusOne();
    Test.assertEqual(ctrl.currentHoleThrows(), "1");

    // Setting persists across Controller instances
    var restoredCtrl = new Controller(new Game(new Course(null, null)));
    Test.assertEqual(restoredCtrl.isStartAtPar(), false);
    Storage.deleteValue("StartAtPar");
    return true;
}

(:test)
function testUseParDisabled(logger) {
    Storage.deleteValue("UsePar");
    Storage.deleteValue("StartAtPar");
    var course = new Course(null, null);
    var game = new Game(course);
    var ctrl = new Controller(game);

    ctrl.editPar = true;
    ctrl.setParEnabled(false);
    Test.assertEqual(ctrl.isParEnabled(), false);
    Test.assertEqual(ctrl.editPar, false);

    // Even when StartAtPar is true, disabling Par forces shots to start at 1
    Test.assertEqual(ctrl.isStartAtPar(), true);
    ctrl.plussOne();
    Test.assertEqual(ctrl.currentHoleThrows(), "1");
    ctrl.plussOne();
    Test.assertEqual(ctrl.currentHoleThrows(), "2");

    ctrl.nextHole();
    ctrl.minusOne();
    Test.assertEqual(ctrl.currentHoleThrows(), "1");

    // Setting persists across Controller instances
    var restoredCtrl = new Controller(new Game(new Course(null, null)));
    Test.assertEqual(restoredCtrl.isParEnabled(), false);
    Storage.deleteValue("UsePar");
    return true;
}
