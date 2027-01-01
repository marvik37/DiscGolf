
using Toybox.System;
using Toybox.WatchUi as Ui;
using Toybox.Timer;


class Time{

    hidden var hour;
    hidden var minutes;
    hidden var time;

    hidden var timer;


    function initialize() {
        getTime();
        timer = new Timer.Timer();
    }

    function start() {
        getTime();
        var delay = (60 - time.sec) * 1000;
        if (delay <= 0) {
            delay = 60000;
        }
        timer.stop();
        timer.start(method(:update), delay, false);
    }

    function stop() {
        timer.stop();
    }

    hidden function getTime() {
        time = System.getClockTime();
        hour = time.hour.format("%02d");
        minutes = time.min.format("%02d");
    }

    function now() {
        getTime();
        return hour + ":" + minutes;
    }

    function update() {
        Ui.requestUpdate();
    }

}