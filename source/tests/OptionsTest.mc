using Toybox.Application.Properties;
using Toybox.Test;

import Toybox.Lang;


(:test)
class OptionsTest {

    static function same(a as Settings, b as Settings) as Boolean {
        return a.orientation == b.orientation && a.cumulative == b.cumulative && a.unzip == b.unzip
            && a.alternate == b.alternate && a.zipDirection == b.zipDirection && a.axisDirection == b.axisDirection
            && a.hourColour == b.hourColour && a.minuteColour == b.minuteColour && a.zipperColour == b.zipperColour
            && a.secondsColour == b.secondsColour && a.unzipGap == b.unzipGap && a.numberGap == b.numberGap;
    }

    // Premium at its defaults draws what Lite draws (section 7). The defaults' indices are read
    // through index(), which falls back to them for a setting that is not there.
    (:test)
    static function theFallbacksAreTheSpecsDefaults(logger as Test.Logger) as Boolean {
        var s = new Settings();
        Test.assertEqual(Options.fallback(Options.ORIENTATION), s.orientation);
        Test.assertEqual(Options.fallback(Options.CUMULATIVE) == 1, s.cumulative);
        Test.assertEqual(Options.fallback(Options.UNZIP) == 1, s.unzip);
        Test.assertEqual(Options.fallback(Options.ALTERNATE) == 1, s.alternate);
        Test.assertEqual(Options.fallback(Options.ZIP_DIRECTION), s.zipDirection);
        Test.assertEqual(Options.fallback(Options.AXIS_DIRECTION), s.axisDirection);
        Test.assertEqual(Options.COLOURS[Options.fallback(Options.HOUR_COLOR)], s.hourColour);
        Test.assertEqual(Options.COLOURS[Options.fallback(Options.MINUTE_COLOR)], s.minuteColour);
        Test.assertEqual(Options.COLOURS[Options.fallback(Options.ZIPPER_COLOR)], s.zipperColour);
        Test.assertEqual(Options.COLOURS[Options.fallback(Options.SECONDS_COLOR)], s.secondsColour);
        Test.assertEqual(Options.UNZIP_GAPS[Options.fallback(Options.UNZIP_GAP)], s.unzipGap);
        Test.assertEqual(Options.NUMBER_GAPS[Options.fallback(Options.NUMBER_GAP)], s.numberGap);
        return true;
    }

    (:test)
    static function liteIsFixedAtTheDefaults(logger as Test.Logger) as Boolean {
        Test.assertMessage(same(Options.settings(false), new Settings()), "Lite draws the defaults");
        return true;
    }

    (:test :lite)
    static function liteHasNoneOfTheSettings(logger as Test.Logger) as Boolean {
        for (var i = 0; i < Options.KEYS.size(); i++) {
            var key = Options.KEYS[i];
            Test.assertEqualMessage(PropertyUtils.getPropertyElseDefault(key, "none"), "none", key);
            Test.assertEqualMessage(Options.index(key), Options.fallback(key), key);
        }
        return true;
    }

    // Every setting steps through each of its values and back, and only Premium stores them. The
    // simulator keeps the property table across runs, so what was there is put back.
    (:test :premium)
    static function everySettingStepsThroughItsValues(logger as Test.Logger) as Boolean {
        for (var i = 0; i < Options.KEYS.size(); i++) {
            var key = Options.KEYS[i];
            var before = Properties.getValue(key);
            var first = Options.index(key);
            var n = Options.labels(key).size();
            for (var j = 1; j <= n; j++) {
                Options.step(key);
                Test.assertEqualMessage(Options.index(key), (first + j) % n, key);
            }
            Properties.setValue(key, before as Properties.ValueType);
        }
        return true;
    }

    // What is stored reaches the face's settings, each setting its own field.
    (:test :premium)
    static function eachSettingChangesTheFace(logger as Test.Logger) as Boolean {
        for (var i = 0; i < Options.KEYS.size(); i++) {
            var key = Options.KEYS[i];
            var before = Properties.getValue(key);
            var was = Options.settings(true);
            Options.step(key);
            Test.assertMessage(!same(was, Options.settings(true)), key);
            Properties.setValue(key, before as Properties.ValueType);
            Test.assertMessage(same(was, Options.settings(true)), key + " put back");
        }
        return true;
    }

    // A value that is not one of the setting's is read as the default.
    (:test :premium)
    static function aValueOutOfRangeIsTheDefault(logger as Test.Logger) as Boolean {
        var before = Properties.getValue(Options.MINUTE_COLOR);
        Properties.setValue(Options.MINUTE_COLOR, 99);
        var got = Options.index(Options.MINUTE_COLOR);
        Properties.setValue(Options.MINUTE_COLOR, -1);
        var low = Options.index(Options.MINUTE_COLOR);
        Properties.setValue(Options.MINUTE_COLOR, before as Properties.ValueType);
        Test.assertEqual(got, 9);
        Test.assertEqual(low, 9);
        return true;
    }

}
