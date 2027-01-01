Extension { #name : 'Magnitude' }

{ #category : '*Iceberg' }
Magnitude >> iceSemanticVersion [
	^ IceSemanticVersion major: self asInteger minor: 0 patch: 0
]
