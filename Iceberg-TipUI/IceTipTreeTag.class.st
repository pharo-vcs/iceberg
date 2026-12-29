"
I am a tag in the tree of the repository browser, and I accept the commands on tags.
"
Class {
	#name : 'IceTipTreeTag',
	#superclass : 'IceTipTreeItem',
	#category : 'Iceberg-TipUI-View-Repository',
	#package : 'Iceberg-TipUI',
	#tag : 'View-Repository'
}

{ #category : 'testing' }
IceTipTreeTag >> canActivateCommand: aCommandClass [
	^ aCommandClass actsOnTag: self
]
