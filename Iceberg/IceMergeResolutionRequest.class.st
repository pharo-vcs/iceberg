"
I am signaled when a merge has conflicts, so the user interface can let the user resolve them. When nobody handles me, my default action answers the merge as it is.

## Variables

### Instance variables

- **merge** (`IceMerge`): the merge to resolve.
"
Class {
	#name : 'IceMergeResolutionRequest',
	#superclass : 'Notification',
	#instVars : [
		'merge'
	],
	#category : 'Iceberg-Errors',
	#package : 'Iceberg',
	#tag : 'Errors'
}

{ #category : 'accessing' }
IceMergeResolutionRequest >> merge [
	^ merge
]

{ #category : 'accessing' }
IceMergeResolutionRequest >> merger: anIceMerge [ 
	
	merge := anIceMerge
]
