using Toybox.Application;
using Toybox.Graphics;
using Toybox.System;
using Toybox.WatchUi;

import Toybox.Lang;


// The watch face: the zipper, and the hour and the minute beside it (design/DESIGN.md). What to
// draw and where is worked out in source/utils; this draws it.
//
// Named after its role rather than View: a class that extended an app's own View overflows the
// stack in its initialiser (wkusnierczyk/garmin-heartrate-time#33).
class Face extends WatchUi.WatchFace {

    private var _asleep as Boolean = false;
    private var _settings as Settings;
    private var _layout as Layout? = null;
    private var _font as Graphics.FontType? = null;
    // Two digits' width, and how far the baseline is under the top of a line.
    private var _cell as Number = 0;
    private var _ascent as Number = 0;
    private var _checker as Graphics.BitmapType? = null;

    function initialize(settings as Settings) {
        WatchFace.initialize();
        _settings = settings;
    }

    // Other settings from the next update on: the layout follows them.
    function use(settings as Settings) as Void {
        _settings = settings;
        _layout = null;
    }

    // Seconds are drawn in high power alone, so a change of power is a change of scene: drawn at
    // once, rather than at the next minute.
    function onEnterSleep() as Void {
        _asleep = true;
        WatchUi.requestUpdate();
    }

    function onExitSleep() as Void {
        _asleep = false;
        WatchUi.requestUpdate();
    }

    function onUpdate(dc as Graphics.Dc) as Void {
        var clock = Now.clockTime();
        draw(dc, Now.scene(_asleep), clock.hour, clock.min, clock.sec, Now.minute());
    }

    // The face at a time, in a scene; now is the absolute minute.
    function draw(dc as Graphics.Dc, scene as Number, hour as Number, minute as Number, second as Number,
            now as Number) as Void {
        dc.setColor(Graphics.COLOR_BLACK, Graphics.COLOR_BLACK);
        dc.clear();
        if (scene == Scene.OFF) {
            return;
        }
        var layout = prepare(dc);
        var burnIn = scene == Scene.ALWAYS_ON;
        var state = (scene == Scene.HIGH_POWER) ? Zipper.at(minute, second, _settings) : Zipper.closed();
        // The numbers first, then the zipper: a number's mask covers its whole line, taller than its
        // digits, and with a horizontal zipper close by would reach over the squares.
        //
        // 24-hour time always: the hour's place is its part of the day, midnight at 0.
        drawNumber(dc, layout, layout.hour(hour, _cell), hour.format("%d"), _settings.hourColour, burnIn, now);
        drawNumber(dc, layout, layout.minute(minute, _cell), minute.format("%02d"), _settings.minuteColour, burnIn, now);
        drawZipper(dc, layout, state, burnIn && now % 2 == 1);
    }

    private function prepare(dc as Graphics.Dc) as Layout {
        if (_font == null) {
            var font = WatchUi.loadResource(Rez.Fonts.Number) as Graphics.FontType;
            _font = font;
            _cell = dc.getTextWidthInPixels("00", font);
            _ascent = Graphics.getFontAscent(font);
        }
        var layout = _layout;
        if (layout == null) {
            layout = new Layout(System.getDeviceSettings().screenWidth, _settings);
            _layout = layout;
        }
        return layout;
    }

    // The unlit squares, then the lit ones, so that the colour is set twice and not 60 times.
    private function drawZipper(dc as Graphics.Dc, layout as Layout, state as Zipper.State, swapped as Boolean) as Void {
        for (var lit = 0; lit < 2; lit++) {
            setColour(dc, lit == 1 ? _settings.secondsColour : _settings.zipperColour);
            for (var i = 0; i < Zipper.SQUARES; i++) {
                if (state.lit(i) == (lit == 1)) {
                    var corner = layout.corner(i, state.shift(i), swapped);
                    fillSquare(dc, corner[0], corner[1], layout.square);
                }
            }
        }
    }

    // A number, right-justified at [right, top of its box]; in always-on, every other pixel of it.
    private function drawNumber(dc as Graphics.Dc, layout as Layout, at as [Number, Number], text as String,
            colour as Number, burnIn as Boolean, now as Number) as Void {
        var font = _font;
        if (font == null) {
            return;
        }
        var top = layout.baseline(at[1]) - _ascent;
        setColour(dc, colour);
        drawText(dc, at[0], top, font, text);
        if (burnIn) {
            // A pixel more each side: the renderer may place a glyph a pixel off.
            mask(dc, at[0] - _cell - 1, top - 1, _cell + 2, dc.getFontHeight(font) + 2, now);
        }
    }

    // The calls that put a pixel on the screen or take one off, and the colour they do it in, apart
    // so that a test's face can record them (FaceTest).
    function setColour(dc as Graphics.Dc, colour as Number) as Void {
        dc.setColor(colour, Graphics.COLOR_TRANSPARENT);
    }

    function fillSquare(dc as Graphics.Dc, x as Number, y as Number, side as Number) as Void {
        dc.fillRectangle(x, y, side, side);
    }

    function drawText(dc as Graphics.Dc, right as Number, top as Number, font as Graphics.FontType, text as String) as Void {
        dc.drawText(right, top, font, text, Graphics.TEXT_JUSTIFY_RIGHT);
    }

    // Blacks out every other pixel of a box, the other half the next minute, with a 128 x 128
    // checkerboard, larger than any number's box (FaceTest).
    function mask(dc as Graphics.Dc, x as Number, y as Number, width as Number, height as Number, now as Number) as Void {
        var checker = _checker;
        if (checker == null) {
            checker = WatchUi.loadResource(Rez.Drawables.Checker) as Graphics.BitmapType;
            _checker = checker;
        }
        dc.setClip(x, y, width, height);
        dc.drawBitmap(Scene.checkerLeft(x, y, now), y, checker);
        dc.clearClip();
    }

}
