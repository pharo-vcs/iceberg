"
I am the libgit callback of a fetch or a clone, and I report the transfer of the git objects through an `IceExternalJob`.

## Variables

### Instance variables

- **job** (`IceExternalJob`): the job displaying the progress.
"
Class {
	#name : 'IceGitTransferProgress',
	#superclass : 'LGitTransferProgressCallback',
	#instVars : [
		'job'
	],
	#category : 'Iceberg-Progress',
	#package : 'Iceberg',
	#tag : 'Progress'
}

{ #category : 'accessing' }
IceGitTransferProgress >> block [
	^ [ :stats :payload | 
		| gitStats |
		gitStats := LGitTransferProgress fromHandle: stats.
		job ensureStarted.
		
		job min: 0.
		job max: gitStats prim_total_objects.
		job current: gitStats prim_received_objects.
		job title: ('Fetching Git objects... ({1}/{2})' format: { gitStats prim_received_objects. gitStats prim_total_objects}).
		
		job changed.
		
		0
	]
]

{ #category : 'initialization' }
IceGitTransferProgress >> initialize [
	super initialize.
	
	job := IceExternalJob new
		title: 'Fetching Git objects...';
		yourself.
		
	self initializeBlock
]

{ #category : 'initialization' }
IceGitTransferProgress >> initializeBlock [
	self signature: self class fnSpec block: self block.
]
