# 0.1.6

* Fix alignment of non-overflowing content inside finite-width viewports by constraining the scroll child's minimum width to the viewport width.

# 0.1.5

* Implement seamless continuous marquee looping with repeated content separated by `MarqflowConfig.gap`.
* Fix post-frame layout scheduling so overlapping callbacks do not cancel pending marquee starts.
* Update `README.md` and `MarqflowConfig.gap` documentation.

# 0.1.4

* Add finite and infinite marquee pass counts through `MarqflowConfig.count`.
* Define `count: 0` as infinite looping and positive values as the total number of complete passes.
* Make `loop` control whether another pass is scheduled; preserve `repeat` as a backwards-compatible compatibility switch.
* Reset the pass counter when the marquee is restarted or its configuration/content changes.
* Expand README usage examples and configuration documentation.

# 0.1.3

* Reduce the default marquee velocity from 20 to 10 logical pixels per second.
* Refocus package documentation on overflowing and localized text.
* Update pub.dev description and topics for text marquee and localization discovery.

# 0.1.2

* Use standard OSI-approved MIT license text.
* Add documentation for `MarqflowController` default constructor.

# 0.1.1

* Fix test suite compilation and imports.
* Respect auto-start configuration and properly initialize reverse direction.
* Preserve default marquee configuration and centered alignment.
* Modernize library directive and add documentation to example widgets.

# 0.1.0

* Initial public development release.
* Add the Marqflow widget with overflow-based horizontal scrolling.
* Add configurable speed, direction, delays, looping, and locale filtering.
* Add an imperative controller for start, pause, resume, and stop.
