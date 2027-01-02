"
I show a merge of Monticello in the merge window of Iceberg. I answer to `IceTipMergePresenter` what it asks an `IceMerge`.

My tree is flat: under the root, each node holds one operation of the merger, in an `IceTipMonticelloOperation`. The choices of the user go directly to the merger, which loads the merged code by itself once the window is closed.

`MCMergeResolutionRequest` creates me for every merge of a version that the image does not include yet, even without conflicts:

	(IceTipMergePresenter forMerger: (IceTipMonticelloMerge on: aMCThreeWayMerger)) openModal isOk
"
Class {
	#name : 'IceTipMonticelloMerge',
	#superclass : 'Object',
	#instVars : [
		'merger',
		'mergeTree'
	],
	#category : 'Iceberg-TipUI-View-Merge',
	#package : 'Iceberg-TipUI',
	#tag : 'View-Merge'
}

{ #category : 'instance creation' }
IceTipMonticelloMerge class >> on: aMCThreeWayMerger [

	^ self new
		  merger: aMCThreeWayMerger;
		  yourself
]

{ #category : 'enumerating' }
IceTipMonticelloMerge >> conflictsDo: aBlock [

	self mergeTree childrenDo: [ :node | node value isConflict ifTrue: [ aBlock value: node value ] ]
]

{ #category : 'testing' }
IceTipMonticelloMerge >> isMerged [

	^ merger isMerged
]

{ #category : 'execution' }
IceTipMonticelloMerge >> loadOperation: anOperation for: aNode [
	"Apply it even if it is a conflict without a choice, which #applyTo: refuses"

	| loader |
	loader := MCPackageLoader new.
	anOperation basicApplyTo: loader.
	loader load
]

{ #category : 'accessing' }
IceTipMonticelloMerge >> mergeTree [

	^ mergeTree ifNil: [
		  mergeTree := IceNode new.
		  "The keys are the operations themselves: two of them can be about the same definition"
		  merger operations do: [ :each | mergeTree at: each put: (IceNode value: (IceTipMonticelloOperation on: each)) ].
		  mergeTree ]
]

{ #category : 'accessing' }
IceTipMonticelloMerge >> merger: aMCThreeWayMerger [

	merger := aMCThreeWayMerger
]

{ #category : 'accessing' }
IceTipMonticelloMerge >> sourceDescription [

	^ 'Current version'
]

{ #category : 'accessing' }
IceTipMonticelloMerge >> targetDescription [

	^ 'Incoming version'
]

{ #category : 'accessing' }
IceTipMonticelloMerge >> targetOperationFor: aNode [
	"The operations go from the code of the image to the incoming code"

	^ aNode value leftOperation inverse
]

{ #category : 'accessing' }
IceTipMonticelloMerge >> unresolvedConflictCount [

	^ merger conflicts count: [ :each | each isResolved not ]
]
