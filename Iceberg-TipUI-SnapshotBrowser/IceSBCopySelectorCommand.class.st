"
I am a command to copy the selector of a method in the snapshot browser.
"
Class {
	#name : 'IceSBCopySelectorCommand',
	#superclass : 'IceSBBrowserAbstractMethodCommand',
	#category : 'Iceberg-TipUI-SnapshotBrowser',
	#package : 'Iceberg-TipUI-SnapshotBrowser'
}

{ #category : 'defaults' }
IceSBCopySelectorCommand class >> defaultName [

	^ 'Copy selector'
]

{ #category : 'executing' }
IceSBCopySelectorCommand >> execute [
	"Browse the selected method"

	Clipboard 
		clipboardText: self selectedMethod selector 
		informing: ('Selector {1} copied to clipboard' format: { self selectedMethod selector })
]
