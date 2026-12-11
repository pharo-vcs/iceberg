"
I replace the action that saves the image in the commit browser tests, and count how often it is executed.

## Variables

### Instance variables

- **timesExecuted** (`Integer`): the number of executions.
"
Class {
	#name : 'IceTipMockSaveImageAction',
	#superclass : 'Object',
	#instVars : [
		'timesExecuted'
	],
	#category : 'Iceberg-UI-Tests-Browsers',
	#package : 'Iceberg-UI-Tests',
	#tag : 'Browsers'
}

{ #category : 'initialization' }
IceTipMockSaveImageAction >> execute [

	timesExecuted := timesExecuted + 1
]

{ #category : 'initialization' }
IceTipMockSaveImageAction >> initialize [ 

	super initialize.
	timesExecuted := 0
]

{ #category : 'accessing' }
IceTipMockSaveImageAction >> timesExecuted [
	^timesExecuted 
]
