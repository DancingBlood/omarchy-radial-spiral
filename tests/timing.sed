s/opened ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None/WlrKeyboardFocus.None/
 /id: menu$/a\                property int frames: 0\n                Connections {\n                    target: menu.Window.window\n                    function onFrameSwapped() {\n                        if (!overlay.opened) return\n                        if (!menu.frames) console.log("swap",overlay.modelData.name,Date.now()-root.started)\n                        menu.frames++\n                    }\n                }\n                Timer { interval: 125; running: overlay.opened; repeat: true; onTriggered: menu.target++ }
 /onOpenedChanged: {/s/menu.reset()/if(!opened)console.log("frames",menu.frames,Date.now()-root.started);menu.frames=0;menu.reset()/
s/mask: Region .*/mask: Region {}/
s/WlrLayershell.layer: WlrLayer.Background/visible: false/
