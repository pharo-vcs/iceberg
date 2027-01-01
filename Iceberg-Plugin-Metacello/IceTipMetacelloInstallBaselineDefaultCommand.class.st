"
I'm a command to install a baseline (default group)
"
Class {
	#name : 'IceTipMetacelloInstallBaselineDefaultCommand',
	#superclass : 'IceTipMetacelloInstallBaselineCommand',
	#category : 'Iceberg-Plugin-Metacello-Commands',
	#package : 'Iceberg-Plugin-Metacello',
	#tag : 'Commands'
}

{ #category : 'defaults' }
IceTipMetacelloInstallBaselineDefaultCommand class >> defaultName [

	^ 'Install baseline (default)'
]

{ #category : 'executing' }
IceTipMetacelloInstallBaselineDefaultCommand >> execute [

	self installBaseline: self package
]
