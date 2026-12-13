"
I am the browser that previews the changes of the working copy before discarding them all.
"
Class {
	#name : 'IceTipDiscardAllChangesPreviewBrowser',
	#superclass : 'IceTipPreviewBrowser',
	#category : 'Iceberg-TipUI-View-Branch',
	#package : 'Iceberg-TipUI',
	#tag : 'View-Branch'
}

{ #category : 'accessing' }
IceTipDiscardAllChangesPreviewBrowser class >> defaultPreferredExtent [
	^ (900 @ 400)
]

{ #category : 'instance creation' }
IceTipDiscardAllChangesPreviewBrowser class >> onRepository: anIceModelRepository [

	^ self on: (IceTipDiscardAllModel new
			   workingCopy: anIceModelRepository entity workingCopy;
				repository: anIceModelRepository entity;
			   yourself)
]

{ #category : 'operations' }
IceTipDiscardAllChangesPreviewBrowser >> doDiscardAll [
	
	self model newDiscardAction 
		onSuccess: [ self closeWindow ];
		executeWithContext: self
]

{ #category : 'initialization' }
IceTipDiscardAllChangesPreviewBrowser >> initializePresenters [ 

	super initializePresenters.
	
	diffPanel
		leftLabel: 'Working Copy (Image)';
		rightLabel: 'Commit to load: ', self loadCommitShortId
]

{ #category : 'private' }
IceTipDiscardAllChangesPreviewBrowser >> loadCommitShortId [

	^ model workingCopy referenceCommit shortId
]

{ #category : 'private - factory' }
IceTipDiscardAllChangesPreviewBrowser >> newActionButton [

	^ self newButton
		label: 'Discard All';
		icon: (self iconNamed: #refresh);
		help: ('Discard all changes from the image and loads the current commit');
		action: [ self doDiscardAll ];
		yourself
]

{ #category : 'accessing' }
IceTipDiscardAllChangesPreviewBrowser >> windowTitle [
	
	^ 'Preview Changes to Discard'
]
