# Visualization

## Before drawing

1. Who uses it: occupant, operator, maintenance? One audience per screen.
2. What do they have to decide or do? Each element serves one of these. Remove the rest.
3. On which device: phone, 7-inch panel, PC? Fix the resolution first.
4. Which states are abnormal, and what should the person do then?

## Page structure

| Level | Content | Rule |
| --- | --- | --- |
| 1 Overview | whole building or machine, alarms, two or three key figures | readable in five seconds |
| 2 Zone or unit | daily control of one system | the most used page |
| 3 Detail | one piece of equipment, setpoints, trends | reached by touching the equipment |
| 4 Maintenance | diagnostics, forced operation, counters | restricted rights |

Small installations need two or three levels. The same header everywhere: title, time, user, alarm state, home button.

## Look

- Neutral background, light grey in a bright room, dark in a control room, and quiet equipment. **Bright colour means that something is abnormal.** This is the idea behind ISA-101.
- One meaning per colour in the whole project. For example: red = urgent alarm, amber = warning, blue = manual or forced, grey = no valid data.
- Never colour alone: add a word, a shape or an icon.
- A number gets its unit and its context: setpoint, limits, or a short trend. "21.4 °C" says less than "21.4 °C, setpoint 21".
- Flat drawings on the pages used every day. Movement only when it shows a measured state: a fan turns because its feedback says so, never for decoration.
- Touch areas of at least 10 mm, with space between them. Dangerous actions away from the common ones.
- Contrast that remains readable in daylight. Test on the real panel.
- Short labels in the words of the site: "Meeting room 2", not "AHU_02_SP".
- `WagoFlatStyle` was the default style on the WAGO project examined. Choose a style in the Visualization Manager rather than colouring each element.

## Always show the truth

- Display the **feedback**, not the command. "Requested" and "running" are two states.
- Four states for equipment: stopped, running, fault, **unknown**.
- Data that is too old turns grey, with the word "no link". Use `examples/FB_CommWatchdog.st`.
- Say why an action is refused: `FB_HmiSetpoint` gives the reason, show it next to the field.
- Show clearly when something is in manual mode, and for how long.

## Alarms

- An alarm requires an action. Otherwise it is an event: log it.
- Text = what, where, what to do. "Pump 2 tripped, check breaker Q12".
- Two or three priorities are enough.
- Filter with a delay and a hysteresis, and group consequences: one lost bus is one alarm, not forty.
- Use *Alarm Configuration* with the alarm table and banner elements, rather than a home-made list.

## CODESYS objects

| Object | Role |
| --- | --- |
| Visualization | one page, or a reusable piece |
| Visualization Manager | style, language, users, memory, number of clients |
| Web Visualization | start page, file name, refresh, scaling, login page |
| `VISU_TASK` | created with the first visualization, calls `VisuElems.Visu_Prg` |

Values found after adding a visualization to a CC100 project (SP22):

| Setting | Default | Advice |
| --- | --- | --- |
| `VISU_TASK` | cyclic 100 ms, priority 15 | keep it slower and lower in priority than the control task |
| Web refresh | 200 ms | 500 ms is enough for a building |
| Maximum clients | 100 | reduce to the real number, e.g. 5 |
| Scaling | anisotropic, distorts | isotropic keeps the proportions |
| Login visualization | empty | fill it in when users are managed |
| Visualization memory, paint buffer | 400000, 50000 | raise only if a message asks for it |

**Reuse.** Draw one pump, give the visualization a `VAR_IN_OUT` interface with a structure, and place it with a frame for each pump. One correction then fixes all of them. Use a frame for page changes as well.

**WAGO elements.** The toolbox shows ready-made elements from the referenced libraries: Scheduler, BuildingHVAC, DALI, SMI, KNX, PowerMeasurement, Datalogger, EnergyDevices, and the WAGO icon sets. Look there before drawing a weekly schedule.

**Languages.** Put texts in text lists from the first day. Turn on Unicode strings when a language needs it.

**Speed.** Few elements per page, small images (SVG or right-sized PNG), no table with hundreds of cells, calculations in a program and not in element expressions.

## Users and access

1. Visualization Manager, *User Management*: create the **runtime-based** user management. The older one, limited to the visualization, is outdated.
2. The generated groups are Administrator, Service, Operator and None. **None is a person who has not logged in**: give it view rights at most.
3. Only Administrator had an automatic logout, after 1 minute. Set one for every group that can act.
4. Map the groups to the device groups, then set the rights **on each element**: operable, visible, hidden.
5. Add login, logout and the current user to the header.
6. Repeat the check in the PLC for what matters. A hidden button is not a protection.
7. Test each account, and the page without login.

## WebVisu

- HTTPS only: certificate for the web server, HTTP redirected. A self-signed certificate causes a browser warning; do not train people to click through it, use one from the site's authority.
- Reachable from the needed network only, and from outside through a VPN. See security.md.
- Several start pages: one Web Visualization object each, with its own file name.
- Test in the browsers and on the phones that will be used.

## Buttons that work

A momentary button can miss a cycle or stay set when the browser disconnects. Let the button **set** a bit, and let the PLC reset it:

```
fbShutter(xUp := xHmiUp, xDown := xHmiDown, xStop := xHmiStop);
xHmiUp := FALSE;
xHmiDown := FALSE;
xHmiStop := FALSE;
```

This suits commands that act on an edge. A hold-to-run movement needs a real push button, not a browser.

Put a small `PRG_HMI_x` program between the screens and the machine. Several people can be connected at once: the last command wins, and the logic has to stand it.

## Generated visualizations (codesys-mcp-toolkit 2.16.1)

Observed with `hmi_export_codesys` on a French CODESYS SP22:

- **Read the "Not applied" list of the result, even when the project compiles.** The page can look right with dead buttons.
- Tap buttons, the toggle switch, the gauge value and the relative movement of a bar were not linked. What worked: buttons with the actions `set` and `reset` plus the pattern above, two buttons instead of a switch, and the bar variable entered by hand.
- On a value card, `min` and `max` add a bar that is not linked either: leave them out.
- The state text in the header is cut at about 20 characters. A lost link needs its own red state, not the grey idle one.
- Exporting again overwrites what was linked by hand.
- Texts drawn on top of each other in the editor can be normal, when variables control their visibility.

## Drawn scenes, isometric or synoptic

A scene suits an overview, a demonstration or training. The rules above still hold: movement follows the feedback, a fault stands out, and setpoints and alarms stay readable without the picture.

Method of the five [isometric screens](https://github.com/LouiJI/louiji-codesys-wago/tree/main/screens), for a page that `hmi_export_codesys` cannot draw. Observed on a French CODESYS SP22, simulation in the editor:

- One background picture, then small transparent pictures on top, each with an "invisible" variable. A turning part is a series of pictures (19 for a barrier arm) chosen by a STRING variable `Pool.name`. A moving part has two INT offsets in pixels.
- Compute names, offsets and visibility in one program. The visualization then holds plain variables only, and the page can be tested without looking at it.
- **Elements without any variable are painted first, under the dynamic ones, whatever their order.** Something that must cover a moving part needs a variable too.
- An object behind another at one moment and in front at the next: draw it twice, before and after the moving part, and show one of the two.
- A script can set every property. `set_property` wants the label in the language of CODESYS (`Mouvement absolu.Mouvement.X`). Find the property by its internal name instead (`m_pAbsoluteAnimation..Data.MoveBy.iX`), see `bind()` in the script. This also links bars and pictures that an English path does not.
- Variables written by a page: `VAR_INPUT` of the program, so that other code can write them as well.
- A page that opens over another one (history, details): a filled rectangle with an input action stops the clicks from reaching what is below.
- Value of a broken sensor: hide it and show dashes. A page that still shows 48.7 °C with the sensor cut misleads.
- A "°" or an accent in a `STRING` literal (`'$B0C'`) was stored as two UTF-8 bytes. Put units in the text of the element, `%s °C`, and other texts in a `WSTRING`.
- User groups on a page add the CODESYS login dialogs. With a style that lacks their pictures the build gives about 100 warnings "configured image does not exist": they come from those dialogs.
- The editor and an MCP bridge share one simulation on a PC: a download from one replaces the program of the other.
- The editor keeps pictures in memory: after a picture changes under the same name, restart CODESYS.

## Check before delivery

- [ ] Each control clicked, and the PLC variable checked
- [ ] Each refusal seen: no rights, out of range, locked
- [ ] Link cut: grey values, "no link", no old value presented as current
- [ ] Alarm raised, acknowledged, cleared
- [ ] Each account tested, and the page without login
- [ ] Real panel, real browser, real light
- [ ] A user who does not know the project finds the main action without help
