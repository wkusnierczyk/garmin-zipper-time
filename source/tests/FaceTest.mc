using Toybox.Application;
using Toybox.Graphics;
using Toybox.System;
using Toybox.Test;

import Toybox.Lang;


// A face that records what it puts on the screen, drawing nothing.
(:test)
class RecordingFace extends Face {

    // x, y, side and colour in turn.
    var squares as Array<Number> = [] as Array<Number>;
    // Right edge, top, text and colour in turn.
    var texts as Array<Number or String> = [] as Array<Number or String>;
    // x, y, width and height in turn.
    var masks as Array<Number> = [] as Array<Number>;
    // How many squares were drawn before the last mask.
    var before as Number = 0;
    private var _colour as Number = 0;

    function initialize(settings as Settings) {
        Face.initialize(settings);
    }

    function setColour(dc as Graphics.Dc, colour as Number) as Void {
        _colour = colour;
    }

    function fillSquare(dc as Graphics.Dc, x as Number, y as Number, side as Number) as Void {
        squares.addAll([x, y, side, _colour] as Array<Number>);
    }

    function drawText(dc as Graphics.Dc, right as Number, top as Number, font as Graphics.FontType, text as String) as Void {
        texts.addAll([right, top, text, _colour] as Array<Number or String>);
    }

    function mask(dc as Graphics.Dc, x as Number, y as Number, width as Number, height as Number, now as Number) as Void {
        masks.addAll([x, y, width, height] as Array<Number>);
        before = squares.size() / 4;
    }

}


(:test)
class FaceTest {

    static function dc() as Graphics.Dc {
        var bitmap = Graphics.createBufferedBitmap({ :width => 64, :height => 64 }).get() as Graphics.BufferedBitmap;
        return bitmap.getDc();
    }

    static function drawn(scene as Number, hour as Number, minute as Number, second as Number, now as Number,
            settings as Settings) as RecordingFace {
        var face = new RecordingFace(settings);
        face.draw(dc(), scene, hour, minute, second, now);
        return face;
    }

    (:test)
    static function theNumbersAreTwentyFourHourAndOnlyMinutesArePadded(logger as Test.Logger) as Boolean {
        var face = drawn(Scene.HIGH_POWER, 6, 5, 0, 0, new Settings());
        Test.assertEqual(face.texts[2], "6");
        Test.assertEqual(face.texts[6], "05");
        face = drawn(Scene.HIGH_POWER, 18, 45, 0, 0, new Settings());
        Test.assertEqual(face.texts[2], "18");
        Test.assertEqual(face.texts[6], "45");
        return true;
    }

    // Section 4.2: whatever the second, the numbers stay where they are.
    (:test)
    static function theNumbersDoNotMoveWithTheSeconds(logger as Test.Logger) as Boolean {
        var settings = new Settings();
        var first = drawn(Scene.HIGH_POWER, 9, 41, 0, 0, settings);
        for (var second = 1; second < 60; second += 7) {
            var face = drawn(Scene.HIGH_POWER, 9, 41, second, 0, settings);
            for (var i = 0; i < first.texts.size(); i++) {
                Test.assertEqualMessage(face.texts[i], first.texts[i], "second " + second);
            }
        }
        return true;
    }

    // Each thing in its own colour: four that no default shares, so that a swapped pair shows.
    (:test)
    static function everythingIsInItsOwnColour(logger as Test.Logger) as Boolean {
        var settings = new Settings();
        settings.hourColour = 0x111111;
        settings.minuteColour = 0x222222;
        settings.zipperColour = 0x333333;
        settings.secondsColour = 0x444444;
        var face = drawn(Scene.HIGH_POWER, 9, 14, 20, 0, settings);
        Test.assertEqual(face.texts[3], 0x111111);
        Test.assertEqual(face.texts[7], 0x222222);
        // Unzipping from the top at second 20: squares 0 to 20 lit, the rest not, by their place.
        var layout = new Layout(System.getDeviceSettings().screenWidth, settings);
        for (var i = 0; i < face.squares.size(); i += 4) {
            var square = (face.squares[i + 1] - layout.origin) / layout.square;
            Test.assertEqualMessage(face.squares[i + 3], (square <= 20) ? 0x444444 : 0x333333, "square " + square);
        }
        // And always-on lights none in the seconds' colour.
        face = drawn(Scene.ALWAYS_ON, 9, 14, 20, 0, settings);
        for (var i = 0; i < face.squares.size(); i += 4) {
            Test.assertEqual(face.squares[i + 3], 0x333333);
        }
        return true;
    }

    // The numbers stand where the layout puts them, the hour first.
    (:test)
    static function theNumbersStandWhereTheLayoutPutsThem(logger as Test.Logger) as Boolean {
        var font = Application.loadResource(Rez.Fonts.Number) as Graphics.FontType;
        var cell = dc().getTextWidthInPixels("00", font);
        for (var axis = 0; axis < 4; axis++) {
            var settings = LayoutTest.settings(axis);
            var layout = new Layout(System.getDeviceSettings().screenWidth, settings);
            var face = drawn(Scene.HIGH_POWER, 9, 41, 0, 0, settings);
            var want = [layout.hour(9, cell), layout.minute(41, cell)] as Array<[Number, Number]>;
            for (var n = 0; n < 2; n++) {
                Test.assertEqual(face.texts[4 * n], want[n][0]);
                Test.assertEqual(face.texts[4 * n + 1], layout.baseline(want[n][1]) - Graphics.getFontAscent(font));
            }
        }
        return true;
    }

    // A number's mask may reach over the zipper, which is therefore drawn after it.
    (:test)
    static function theZipperIsDrawnOverTheMasks(logger as Test.Logger) as Boolean {
        for (var axis = 0; axis < 4; axis++) {
            var settings = LayoutTest.settings(axis);
            settings.numberGap = 4;
            settings.unzipGap = 1;
            var face = drawn(Scene.ALWAYS_ON, 9, 41, 0, 0, settings);
            Test.assertEqual(face.masks.size(), 8);
            Test.assertEqualMessage(face.before, 0, "no square is drawn before a mask");
        }
        return true;
    }

    (:test)
    static function nothingIsDrawnWithTheDisplayOff(logger as Test.Logger) as Boolean {
        var face = drawn(Scene.OFF, 9, 41, 27, 0, new Settings());
        Test.assertEqual(face.squares.size() + face.texts.size() + face.masks.size(), 0);
        return true;
    }

    // Section 6: without seconds the face is the same at any second of a minute.
    (:test)
    static function lowPowerShowsNoSeconds(logger as Test.Logger) as Boolean {
        var settings = new Settings();
        var early = drawn(Scene.LOW_POWER, 9, 41, 3, 10, settings);
        var late = drawn(Scene.LOW_POWER, 9, 41, 50, 11, settings);
        Test.assertEqual(early.squares.size(), 4 * Zipper.SQUARES);
        Test.assertEqual(early.squares.toString(), late.squares.toString());
        Test.assertEqualMessage(early.masks.size(), 0, "MIP has no burn-in, and no mask");
        return true;
    }

    // Section 6.1, the burn-in protector's rule: no pixel lit two minutes running. The squares of
    // one minute and of the next share no pixel, and all else lit is text inside a mask, which
    // swaps its own (SceneTest).
    (:test)
    static function alwaysOnLightsNoPixelTwoMinutesRunning(logger as Test.Logger) as Boolean {
        for (var axis = 0; axis < 4; axis++) {
            var settings = LayoutTest.settings(axis);
            // Across an hour's end, where the minute's parity must still change.
            var one = drawn(Scene.ALWAYS_ON, 9, 59, 0, 100, settings);
            var two = drawn(Scene.ALWAYS_ON, 10, 0, 0, 101, settings);
            Test.assertEqual(one.squares.size(), 4 * Zipper.SQUARES);
            for (var i = 0; i < one.squares.size(); i += 4) {
                for (var j = 0; j < two.squares.size(); j += 4) {
                    if ((one.squares[i] - two.squares[j]).abs() < one.squares[i + 2]
                        && (one.squares[i + 1] - two.squares[j + 1]).abs() < one.squares[i + 2]) {
                        logger.error("axis " + axis + ": squares " + i / 4 + " and " + j / 4 + " overlap");
                        return false;
                    }
                }
            }
            masked(one);
            masked(two);
        }
        return true;
    }

    // Both numbers' line boxes are wholly under their masks, which the checkerboard covers.
    private static function masked(face as RecordingFace) as Void {
        var font = Application.loadResource(Rez.Fonts.Number) as Graphics.FontType;
        Test.assertEqual(face.masks.size(), 8);
        for (var n = 0; n < 2; n++) {
            var right = face.texts[4 * n] as Number;
            var top = face.texts[4 * n + 1] as Number;
            var left = right - dc().getTextWidthInPixels(face.texts[4 * n + 2] as String, font);
            var x = face.masks[4 * n];
            var y = face.masks[4 * n + 1];
            Test.assertMessage(x < left && x + face.masks[4 * n + 2] > right, "across");
            Test.assertMessage(y < top && y + face.masks[4 * n + 3] > top + dc().getFontHeight(font), "down");
            Test.assertMessage(face.masks[4 * n + 2] < 128 && face.masks[4 * n + 3] < 128, "the bitmap covers it");
        }
    }

    // The font as the layout takes it: its baseline where its .fnt says, and two digits' width
    // the same whichever they are.
    (:test)
    static function theFontIsWhatTheLayoutAssumes(logger as Test.Logger) as Boolean {
        var font = Application.loadResource(Rez.Fonts.Number) as Graphics.FontType;
        var size = new Layout(System.getDeviceSettings().screenWidth, new Settings()).font;
        var ascent = Graphics.getFontAscent(font);
        logger.debug("size " + size + ", ascent " + ascent + ", height " + Graphics.getFontHeight(font));
        Test.assertMessage((ascent - 1.12 * size).abs() <= 1, "the ascent is Space Mono's");
        for (var d = 0; d < 10; d++) {
            Test.assertEqual(dc().getTextWidthInPixels(d.toString() + d, font), dc().getTextWidthInPixels("00", font));
        }
        return true;
    }

    // Every scene drawn for real, with the real fonts and bitmaps, in both editions' builds.
    (:test)
    static function everySceneDraws(logger as Test.Logger) as Boolean {
        for (var axis = 0; axis < 4; axis++) {
            var face = new Face(LayoutTest.settings(axis));
            for (var scene = Scene.OFF; scene <= Scene.HIGH_POWER; scene++) {
                face.draw(dc(), scene, 23, 59, 59, 12345);
            }
        }
        return true;
    }

}
