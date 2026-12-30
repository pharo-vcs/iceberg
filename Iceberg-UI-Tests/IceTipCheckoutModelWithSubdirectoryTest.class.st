"
I run the tests of the checkout preview on a repository that has its sources in a subdirectory.
"
Class {
	#name : 'IceTipCheckoutModelWithSubdirectoryTest',
	#superclass : 'IceTipCheckoutModelTest',
	#category : 'Iceberg-UI-Tests-Browsers',
	#package : 'Iceberg-UI-Tests',
	#tag : 'Browsers'
}

{ #category : 'testing' }
IceTipCheckoutModelWithSubdirectoryTest class >> shouldInheritSelectors [

	^ true
]

{ #category : 'running' }
IceTipCheckoutModelWithSubdirectoryTest >> newFixture [

	^ super newFixture
		  subdirectory: 'src';
		  yourself
]
