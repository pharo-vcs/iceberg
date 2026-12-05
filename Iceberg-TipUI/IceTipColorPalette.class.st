"
I turn a color role into a color. A role says what a displayed state means (`#normal`, `#danger`, `#warning`, `#success`, `#disabledText`, `#disabled`), as answered by `IceTipTextDecorator>>#colorRole`. I answer the color the current theme uses for it, with `colorFor:`, and the Spec style class that draws a label in that color, with `styleClassFor:` (the classes are contributed by `IceTipStyleContributor>>#addColorRoleClassesTo:`).

## Examples

```
IceTipColorPalette exampleColors
```

## Design Rationale

- Decorators and models say what a state means; I decide how it looks. So only I depend on the UI theme, instead of every decorator.
- I am the only place in Iceberg that asks the Morphic theme (`Smalltalk ui theme`) for colors. When Spec provides semantic colors on the application, only I need to change (see issue #2146).
- An unknown role raises an error instead of falling back to a default color, so a typo in a role is found at once.

## Usage

1. Presenters that color text after a decorator create me (`IceTipRepositoryGroupPanel>>#initializeRepositoryList`, `IceTipWorkingCopyBrowser>>#initializePackagesTable`, `IceTipWorkingCopyStatusBarPresenter>>#model:`), and `IceTipTextDecorator>>#color` creates me to keep answering a color.
2. They send me `colorFor:` with the decorator's `colorRole`, each time a color is displayed. Labels use a style class instead: `IceTipWorkingCopyStatusBarPresenter>>#styleStatusLabelFor:` asks me `styleClassFor:`.

I have no state: I read the theme each time, so a theme change is visible at the next refresh.
"
Class {
	#name : 'IceTipColorPalette',
	#superclass : 'Object',
	#category : 'Iceberg-TipUI-Model',
	#package : 'Iceberg-TipUI',
	#tag : 'Model'
}

{ #category : 'examples' }
IceTipColorPalette class >> exampleColors [

	<example>
	| palette |
	palette := self instanceDefault.
	^ (#( #normal #danger #warning #success #disabledText #disabled ) collect: [ :role | role -> (palette colorFor: role) ]) inspect
]

{ #category : 'instances' }
IceTipColorPalette class >> instanceDefault [

	<sampleInstance>
	^ self new
]

{ #category : 'accessing' }
IceTipColorPalette >> colorFor: aRole [
	"Answer the color the current theme uses for aRole, a symbol such as #danger answered by IceTipTextDecorator>>#colorRole"

	^ (self themeColorReaderFor: aRole) value: self theme
]

{ #category : 'accessing' }
IceTipColorPalette >> roles [

	^ #( #normal #danger #warning #success #disabledText #disabled )
]

{ #category : 'accessing' }
IceTipColorPalette >> styleClassFor: aRole [
	"Answer the name of the Spec style class that colors a label for aRole (see IceTipStyleContributor)"

	(self roles includes: aRole) ifFalse: [ self error: 'Unknown color role: ' , aRole printString ].
	^ 'ice' , aRole capitalized
]

{ #category : 'accessing' }
IceTipColorPalette >> theme [
	"The only place where Iceberg asks the Morphic theme for colors (see issue #2146)"

	^ Smalltalk ui theme
]

{ #category : 'accessing' }
IceTipColorPalette >> themeColorNameFor: aRole [
	"Answer the name of the theme color of aRole, as Spec style sheets name it (EnvironmentColor)"

	^ self themeColorNames at: aRole ifAbsent: [ self error: 'Unknown color role: ' , aRole printString ]
]

{ #category : 'private' }
IceTipColorPalette >> themeColorNames [

	^ Dictionary newFrom: {
		  (#normal -> 'text').
		  (#danger -> 'dangerText').
		  (#warning -> 'warningText').
		  (#success -> 'successText').
		  (#disabledText -> 'disabledText').
		  (#disabled -> 'disabled') }
]

{ #category : 'private' }
IceTipColorPalette >> themeColorReaderFor: aRole [

	^ self themeColorReaders at: aRole ifAbsent: [ self error: 'Unknown color role: ' , aRole printString ]
]

{ #category : 'private' }
IceTipColorPalette >> themeColorReaders [

	^ Dictionary newFrom: {
		  (#normal -> [ :theme | theme textColor ]).
		  (#danger -> [ :theme | theme dangerTextColor ]).
		  (#warning -> [ :theme | theme warningTextColor ]).
		  (#success -> [ :theme | theme successTextColor ]).
		  (#disabledText -> [ :theme | theme disabledTextColor ]).
		  (#disabled -> [ :theme | theme disabledColor ]) }
]
