import Toybox.Activity;
import Toybox.Graphics;
import Toybox.Lang;
import Toybox.WatchUi;
import Toybox.System;

class OnlySpeedView extends WatchUi.DataField {    
    private var bckColor;
    private var forColor;
    private var indColor;
    private var center; 
    
    const convMps2Kn = 1.9438 as Numeric;  // Meters per second to knots
    
    // Initialize with safe default values
    private var _maxSpeed as Numeric = 0.01;
    private var _avgSpeed as Numeric = 0.0;
    private var _actSpeed as Numeric = 0.0;

    private var indVal1 as Numeric = 0;
    private var indVal2 as Numeric = 0;

    // Font resources - initialize as null
    private var Monofonto_25 as FontResource?;
    private var VipnagorgiallaRg_14 as FontResource?;
    private var PenStation_100 as FontResource?;

    // Add a state flag to track initialization
    private var isInitialized as Boolean = false;

    function initialize() {
        DataField.initialize();
        
        try {
            loadResources();
            isInitialized = true;
        } catch(ex) {
            System.println("Initialization failed: " + ex.toString());
            isInitialized = false;
        }
    }

    private function loadResources() as Void {
        try {
            Monofonto_25 = WatchUi.loadResource(Rez.Fonts.Monofonto_25);
            VipnagorgiallaRg_14 = WatchUi.loadResource(Rez.Fonts.VipnagorgiallaRg_14);
            PenStation_100 = WatchUi.loadResource(Rez.Fonts.PenStation_100);
        } catch(ex) {
            System.println("Resource loading failed: " + ex.toString());
            throw ex;
        }
    }

    // Set your layout here. Anytime the size of obscurity of
    // the draw context is changed this will be called.
    function onLayout(dc as Dc) as Void {
        try {
            View.setLayout(Rez.Layouts.MainLayout(dc));
            center = dc.getWidth() / 2;
        } catch(ex) {
            System.println("Layout failed: " + ex.toString());
            center = dc.getWidth() / 2;
        }
    }


    // The given info object contains all the current workout information.
    // Calculate a value and save it locally in this method.
    // Note that compute() and onUpdate() are asynchronous, and there is no
    // guarantee that compute() will be called before onUpdate().
    // See Activity.Info in the documentation for available information.
    function compute(info as Activity.Info) as Void {
        try {
            if(info has :maxSpeed && info.maxSpeed != null) {
                _maxSpeed = (info.maxSpeed > 0) ? (info.maxSpeed * convMps2Kn) : 0.01;
            }
            if(info has :currentSpeed && info.currentSpeed != null) {
                _actSpeed = info.currentSpeed * convMps2Kn;
            }
            if(info has :averageSpeed && info.averageSpeed != null) {
                _avgSpeed = info.averageSpeed * convMps2Kn;
            }

            computeIndicatorValues();

        } catch(ex) {
            System.println("Compute error: " + ex.toString());
            // Reset to safe values
            _maxSpeed = 0.01;
            _actSpeed = 0.0;
            _avgSpeed = 0.0;
            indVal1 = 121;
            indVal2 = 0;
            indColor = Graphics.COLOR_RED;
        }
    }

    private function computeIndicatorValues() as Void {
        // Avoid division by zero and calculate indicator color and position
        if (_actSpeed >= _avgSpeed) {
            indVal1 = 121;
            indColor = Graphics.COLOR_GREEN;
            indVal2 = _actSpeed >= _maxSpeed ? 93 : (93.0 * (_actSpeed / _maxSpeed)).toNumber();          
        } else if (_avgSpeed > 0) {
            indVal1 = (119.0 - (93.0 * (1.0 - (_actSpeed / _avgSpeed)))).toNumber();
            indVal2 = 121 - indVal1;
            indColor = Graphics.COLOR_RED;
        } else {
            indVal1 = 121;
            indVal2 = 0;
            indColor = Graphics.COLOR_RED;
        }
    }

    function onHide() as Void {
        try {
            Monofonto_25 = null;
            VipnagorgiallaRg_14 = null;
            PenStation_100 = null;
            isInitialized = false;
        } catch(ex) {
            System.println("Hide error: " + ex.toString());
        }
    }

    private function drawSafeText(dc as Dc, x as Number, y as Number, font as FontResource?, text as String, justify as Graphics.TextJustification) as Void {
        try {
            if (font != null) {
                dc.drawText(x, y, font, text, justify);
            } else {
                // Fallback to system font if custom font fails
                dc.drawText(x, y, Graphics.FONT_SMALL, text, justify);
            }
        } catch(ex) {
            System.println("Draw text error: " + ex.toString());
            // Last resort fallback
            dc.drawText(x, y, Graphics.FONT_TINY, text, justify);
        }
    }


    // Display the value you computed here. This will be called
    // once a second when the data field is visible.
    function onUpdate(dc as Dc) as Void {
        try {
            if (!isInitialized) {
                loadResources();
                isInitialized = true;
            }

            // Set the background color
            bckColor = getBackgroundColor();
            (View.findDrawableById("Background") as Text).setColor(bckColor);

            // Set the foreground color depending on the background color
            forColor = bckColor == Graphics.COLOR_BLACK ? Graphics.COLOR_WHITE : Graphics.COLOR_BLACK;       

            // Call parent's onUpdate(dc) to redraw the layout
            View.onUpdate(dc);
            dc.setColor(forColor, bckColor);

            center = dc.getWidth()/2;

            // Draw all elements with safe drawing methods
            drawLines(dc);
            drawSpeedValues(dc);
            drawIndicator(dc);

        } catch(ex) {
            System.println("Update error: " + ex.toString());
            // Draw minimal fallback display
            drawFallbackDisplay(dc);
        }
    }

    // Skalierungsfunktionen für X- und Y-Koordinaten basierend auf Referenzgröße 240x240
    function scaleX(value as Number, dc as Dc) as Number {
        return ((value / 240.0) * dc.getWidth()).toNumber();
    }

    function scaleY(value as Number, dc as Dc) as Number {
        return ((value / 240.0) * dc.getHeight()).toNumber();
    }


    private function drawLines(dc as Dc) as Void {
        try {
            // Draw the rectangle
            dc.setColor(forColor, bckColor);
            dc.setPenWidth(1);
            dc.drawRectangle(scaleX(120 - 95, dc), scaleY(160, dc), scaleX(190, dc), scaleY(14, dc));
            dc.drawLine(scaleX(120, dc), scaleY(160, dc), scaleX(120, dc), scaleY(174, dc));    

            dc.setColor(indColor, bckColor);
            dc.setPenWidth(3);

            // Draw the top lines
            dc.drawLine(scaleX(37, dc), scaleY(41, dc), scaleX(87, dc), scaleY(41, dc));
            dc.drawLine(scaleX(154, dc), scaleY(41, dc), scaleX(195, dc), scaleY(41, dc));

            // Draw the bottom lines
            dc.drawLine(scaleX(37, dc), scaleY(198, dc), scaleX(87, dc), scaleY(198, dc));
            dc.drawLine(scaleX(154, dc), scaleY(198, dc), scaleX(195, dc), scaleY(198, dc));        
        } catch(ex) {
            System.println("Draw lines error: " + ex.toString());
        }
    }

    private function drawSpeedValues(dc as Dc) as Void {
        try {
            dc.setColor(forColor, bckColor);

            // Draw the MAX text
            drawSafeText(dc, center, scaleY(10, dc), VipnagorgiallaRg_14, "MAX", Graphics.TEXT_JUSTIFY_CENTER);

            // Draw the MAX speed value 
            drawSafeText(dc, center, scaleY(27, dc), Monofonto_25, _maxSpeed.format("%04.1f"), Graphics.TEXT_JUSTIFY_CENTER);

            // Draw the current speed        
            drawSafeText(dc, center + scaleX(5, dc), scaleY(65, dc), PenStation_100, _actSpeed.format("%04.1f"), Graphics.TEXT_JUSTIFY_CENTER);

            // Draw the AVG speed value 
            drawSafeText(dc, center, scaleY(184, dc), Monofonto_25, _avgSpeed.format("%04.1f"), Graphics.TEXT_JUSTIFY_CENTER);

            // Draw the AVG text + unit
            drawSafeText(dc, center, scaleY(215, dc), VipnagorgiallaRg_14, "AVG - kn", Graphics.TEXT_JUSTIFY_CENTER);
        } catch(ex) {
            System.println("Draw speed values error: " + ex.toString());
        }
    }

    private function drawIndicator(dc as Dc) as Void {
        try {
            // Draw the trend indicator
            dc.setColor(indColor, bckColor);
            dc.fillRectangle(scaleX(indVal1, dc), scaleY(161, dc), scaleX(indVal2, dc), scaleY(12, dc));
        } catch(ex) {
            System.println("Draw indicator error: " + ex.toString());
        }
    }

    private function drawFallbackDisplay(dc as Dc) as Void {
        try {
            dc.setColor(forColor, bckColor);
            dc.clear();
            // Draw just the current speed in system font as fallback
            dc.drawText(dc.getWidth()/2, dc.getHeight()/2, Graphics.FONT_MEDIUM, _actSpeed.format("%0.1f"), Graphics.TEXT_JUSTIFY_CENTER);
        } catch(ex) {
            System.println("Fallback display error: " + ex.toString());
        }
    }
}
