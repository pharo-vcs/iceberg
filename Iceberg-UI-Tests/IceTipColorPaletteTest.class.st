"
I check that `IceTipColorPalette` turns each color role into the color of the current theme, and rejects unknown roles.
"
Class {
	#name : 'IceTipColorPaletteTest',
	#superclass : 'TestCase',
	#instVars : [
		'palette'
	],
	#category : 'Iceberg-UI-Tests-Model',
	#package : 'Iceberg-UI-Tests',
	#tag : 'Model'
}

{ #category : 'running' }
IceTipColorPaletteTest >> setUp [

	super setUp.
	palette := IceTipColorPalette new
]

{ #category : 'tests' }
IceTipColorPaletteTest >> testDangerIsThemeDangerTextColor [

	self assert: (palette colorFor: #danger) equals: palette theme dangerTextColor
]

{ #category : 'tests' }
IceTipColorPaletteTest >> testDisabledIsThemeDisabledColor [

	self assert: (palette colorFor: #disabled) equals: palette theme disabledColor
]

{ #category : 'tests' }
IceTipColorPaletteTest >> testDisabledTextIsThemeDisabledTextColor [

	self assert: (palette colorFor: #disabledText) equals: palette theme disabledTextColor
]

{ #category : 'tests' }
IceTipColorPaletteTest >> testEachRoleHasAStyleClass [

	| styleClassNames |
	styleClassNames := IceTipStyleContributor new styleSheetContribution styles collect: [ :each | each name ].
	palette roles do: [ :role | self assert: (styleClassNames includes: (palette styleClassFor: role)) ]
]

{ #category : 'tests' }
IceTipColorPaletteTest >> testNormalIsThemeTextColor [

	self assert: (palette colorFor: #normal) equals: palette theme textColor
]

{ #category : 'tests' }
IceTipColorPaletteTest >> testSuccessIsThemeSuccessTextColor [

	self assert: (palette colorFor: #success) equals: palette theme successTextColor
]

{ #category : 'tests' }
IceTipColorPaletteTest >> testThemeColorNameOfEachRoleNamesItsColor [

	palette roles do: [ :role |
		self
			assert: (SpStyleEnvironmentColorVariable new
				 name: (palette themeColorNameFor: role);
				 value) asColor
			equals: (palette colorFor: role) ]
]

{ #category : 'tests - errors' }
IceTipColorPaletteTest >> testUnknownRoleRaisesError [

	self
		should: [ palette colorFor: #unknownRole ]
		raise: Error
		withExceptionDo: [ :error | self assert: error messageText equals: 'Unknown color role: #unknownRole' ]
]

{ #category : 'tests' }
IceTipColorPaletteTest >> testWarningIsThemeWarningTextColor [

	self assert: (palette colorFor: #warning) equals: palette theme warningTextColor
]
