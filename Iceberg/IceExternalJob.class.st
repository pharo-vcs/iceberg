"
I report the progress of a long operation run by libgit, such as a clone, a fetch or a checkout, as a job the image displays. The libgit progress callbacks create me and update me from their own process, so I protect my state with a mutex.

## Variables

### Instance variables

- **title** (`String`): the text displayed with the progress.
- **started** (`Boolean`): whether the job was announced as started.
- **min** (`Integer`): the lowest value of the progress.
- **max** (`Integer`): the highest value of the progress.
- **current** (`Integer`): the current value of the progress.
- **mutex** (`Mutex`): protects my state from the concurrent updates of the callbacks.
"
Class {
	#name : 'IceExternalJob',
	#superclass : 'Object',
	#instVars : [
		'title',
		'started',
		'min',
		'max',
		'current',
		'mutex'
	],
	#category : 'Iceberg-Progress',
	#package : 'Iceberg',
	#tag : 'Progress'
}

{ #category : 'events' }
IceExternalJob >> changed [
	
	started ifFalse: [ ^ self ].
	mutex critical: [ 
		Job jobAnnouncer announce: (JobChange on: self) ].
	current = max ifTrue: [ self end ]
]

{ #category : 'accessing' }
IceExternalJob >> current: anInteger [ 
	current := anInteger 
]

{ #category : 'events' }
IceExternalJob >> end [

	mutex critical: [ 
		Job jobAnnouncer announce: (JobEnd on: self) ].
	started := false
]

{ #category : 'events' }
IceExternalJob >> ensureStarted [

	started ifFalse: [ self start ]
]

{ #category : 'initialization' }
IceExternalJob >> initialize [

	super initialize.
	mutex := Mutex new.
	started := false.
	current := 0.
	min := 0. 
	max := 100
]

{ #category : 'accessing' }
IceExternalJob >> isRunning [

	^ started 
]

{ #category : 'accessing' }
IceExternalJob >> max: anInteger [ 
	max := anInteger
]

{ #category : 'accessing' }
IceExternalJob >> min: anInteger [

	min := anInteger 
]

{ #category : 'accessing' }
IceExternalJob >> owner [
	^ nil
]

{ #category : 'accessing' }
IceExternalJob >> progress [
	
	^ min >= max ifTrue: [ 1 ] ifFalse: [ (current - min) / (max - min) ]
]

{ #category : 'events' }
IceExternalJob >> start [

	started := true.
	mutex critical: [
		Job jobAnnouncer announce: (JobStart on: self) ]
]

{ #category : 'accessing' }
IceExternalJob >> title [
	^ title
]

{ #category : 'accessing' }
IceExternalJob >> title: aString [ 
	title := aString
]
