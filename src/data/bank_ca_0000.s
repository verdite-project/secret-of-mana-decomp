; data/bank_ca_0000.s
; CA:0000-CB:0000
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_CA"

.export EventScripts_High, data_CAB57F, data_CAB5B8, data_CAB5C5, data_CAB5CD, data_CAB614
.export data_CAB64E, data_CAB651, data_CAB662, data_CAB690, data_CAB730, data_CAB766, data_CAB83E
.export data_CAB89D, data_CAB940, data_CAB988, data_CAB9FC, data_CABA13, data_CABA33, data_CABAB7
.export data_CABAD5, data_CABB0D, data_CABB20, data_CABB3C, data_CABB6F, data_CABBAF, data_CABC3A
.export data_CABC5D, data_CABC82, data_CABCDD, data_CABD25, data_CABD97, data_CABD9F, data_CABDA6
.export data_CABDB3, data_CABDC0, data_CABDCF, data_CABDEE, data_CABDFC, data_CABDFD
.export Setup_PaletteLists, data_CABE70, data_CABE9A, data_CABEB5, data_CABEBA, data_CABF10
.export data_CABF84, data_CABF85, data_CABF8B, data_CABF8F, data_CABF92, data_CABF94, data_CABF99
.export data_CABF9E, data_CABFBE, data_CABFBF, data_CAC002, data_CAC029, data_CAC081, data_CAC084
.export data_CAC085, data_CAC094, data_CAC152, data_CAC1AA, data_CAC1DD, data_CAC284, data_CAC285
.export data_CAC293, data_CAC294, data_CAC2A3, data_CAC2A8, data_CAC336, data_CAC362, data_CAC38F
.export data_CAC3B7, data_CAC405, data_CAC432, data_CAC4D0, data_CAC4FA, data_CAC501, data_CAC530
.export data_CAC544, data_CAC566, data_CAC586, data_CAC58C, data_CAC58F, data_CAC59B, data_CAC5A2
.export data_CAC5A5, data_CAC5AC, data_CAC5DC, data_CAC5FE, data_CAC629, data_CAC642, data_CAC662
.export data_CAC684, data_CAC685, data_CAC6AA, data_CAC6CD, data_CAC765, data_CAC78E, data_CAC7B0
.export data_CAC7D6, data_CAC801, data_CAC802, data_CAC82F, data_CAC865, data_CAC881, data_CAC884
.export data_CAC885, data_CAC886, data_CAC888, data_CAC88A, data_CAC88C, data_CAC88D, data_CAC893
.export data_CAC894, data_CAC899, data_CAC8A1, data_CAC8AB, data_CAC8AE, data_CAC8B6, data_CAC8E3
.export data_CAC901, data_CAC951, data_CAC979, data_CAC98B, data_CAC9D4, data_CACA02, data_CACA85
.export data_CACA88, data_CACA8F, data_CACA93, data_CACA94, data_CACA97, data_CACA99, data_CACA9B
.export data_CACAA3, data_CACAC8, data_CACB03, data_CACB43, data_CACB80, data_CACB96, data_CACC15
.export data_CACC16, data_CACC2B, data_CACC31, data_CACC37, data_CACC3D, data_CACC43, data_CACC49
.export data_CACC4F, data_CACC55, data_CACC5B, data_CACC61, data_CACC67, data_CACC6D, data_CACC73
.export data_CACC79, data_CACC7F, data_CACC80, data_CACC85, data_CACCB3, data_CACCCD, data_CACD20
.export data_CACD24, data_CACD4E, data_CACD56, data_CACD57, data_CACD58, data_CACDD1, data_CACE0D
.export data_CACE32, data_CACE33, data_CACE34, data_CACE35, data_CACE36, data_CACE37, data_CACE38
.export data_CACE41, data_CACE4B, data_CACE55, data_CACE5F, data_CACE69, data_CACE74, data_CACE7F
.export data_CACE8A, data_CACE95, data_CACE96, data_CACE97, data_CACE98, data_CACE99, data_CACE9A
.export data_CACE9B, data_CACE9C, data_CACEB3, data_CACEE0, data_CACF30, data_CACF35, data_CACF3D
.export data_CACF45, data_CACF4D, data_CACF65, data_CACF6A, data_CACF6F, data_CACF74, data_CACF79
.export data_CACF7E, data_CACF83, data_CACF88, data_CACF8D, data_CACF92, data_CACF97, data_CACF9C
.export data_CACFA1, data_CACFA6, data_CACFAB, data_CACFB0, data_CACFB5, data_CACFBA, data_CACFBB
.export data_CACFBC, data_CACFBD, data_CACFBE, data_CACFBF, data_CACFC0, data_CACFC1, data_CACFE9
.export data_CAD019, data_CAD049, data_CAD079, data_CAD099, data_CAD0C9, data_CAD0F9, data_CAD121
.export data_CAD134, data_CAD148, data_CAD15D, data_CAD174, data_CAD188, data_CAD19B, data_CAD1AD
.export data_CAD1C0, data_CAD1D8, data_CAD1D9, data_CAD1DA, data_CAD238, data_CAD26D, data_CAD316
.export data_CAD346, data_CAD383, data_CAD38D, data_CAD393, data_CAD423, data_CAD42B, data_CAD433
.export data_CAD507, data_CAD50D, data_CAD6B4, data_CAD6CD, data_CAD6FC, data_CAD70C, data_CAD73E
.export data_CAD761, data_CAD79A, data_CAD7CA, data_CAD7CB, data_CAD815, data_CAD816, data_CAD817
.export data_CAD818, data_CAD89B, data_CAD8B5, data_CAD8E3, data_CAD8E8, data_CAD8F7, data_CAD901
.export data_CAD90B, data_CAD910, data_CAD98E, data_CAD9A9, data_CAD9CD, data_CADA16, data_CADA33
.export data_CADA64, data_CADA65, data_CADA6A, data_CADACB, data_CADC2F, data_CADC62, data_CADC79
.export data_CADC94, data_CADCBA, data_CADCD8, data_CADCFD, data_CADCFE, data_CADCFF, data_CADD12
.export data_CADE0E, data_CADE17, data_CADF48, data_CADF66, data_CADF8E, data_CADFC2, data_CADFC3
.export data_CADFF1, data_CAE07C, data_CAE07D, data_CAE08E, data_CAE09B, data_CAE0A3, data_CAE0D8
.export data_CAE0F9, data_CAE104, data_CAE114, data_CAE121, data_CAE129, data_CAE131, data_CAE300
.export data_CAE32B, data_CAE32C, data_CAE34C, data_CAE38E, data_CAE3BA, data_CAE405, data_CAE416
.export data_CAE44F, data_CAE45A, data_CAE486, data_CAE4B0, data_CAE4E4, data_CAE4FE, data_CAE518
.export data_CAE547, data_CAE57C, data_CAE5BE, data_CAE5DC, data_CAE5F9, data_CAE65D, data_CAE65E
.export data_CAE65F, data_CAE678, data_CAE6B0, data_CAE6C6, data_CAE6E5, data_CAE76B, data_CAE79A
.export data_CAE7BE, data_CAE7D3, data_CAE844, data_CAE875, data_CAE88E, data_CAE8BC, data_CAE8E8
.export data_CAE911, data_CAE992, data_CAE9A0, data_CAEA10, data_CAEA50, data_CAEA84, data_CAEAB6
.export data_CAEB2E, data_CAEB71, data_CAEBA2, data_CAEBBC, data_CAEBEC, data_CAEC18, data_CAEC45
.export data_CAEC88, data_CAED4C, data_CAEDCB, data_CAEDFE, data_CAEE01, data_CAEE04, data_CAEE07
.export data_CAEE2F, data_CAEE43, data_CAEEDF, data_CAEF0E, data_CAEF60, data_CAEF84, data_CAEFA8
.export data_CAF047, data_CAF0A5, data_CAF0D8, data_CAF0F7, data_CAF19B, data_CAF1F6, data_CAF293
.export data_CAF2C6, data_CAF2C7, data_CAF2C8, data_CAF2C9, data_CAF2CA, data_CAF2CB, data_CAF2CC
.export data_CAF2CD, data_CAF2CE, data_CAF2CF, data_CAF2D0, data_CAF2D1, data_CAF2D2, data_CAF2D3
.export data_CAF2D4, data_CAFBE3, data_CAFE30, data_CAFF0F, data_CAFF15, data_CAFF29, data_CAFF2A
.export data_CAFFFF

EventScripts_High:
    .addr .loword(EventScripts_High+3074)
    .addr .loword(EventScripts_High+3652)
    .addr .loword(EventScripts_High+3653)
    .addr .loword(EventScripts_High+3654)
    .addr .loword(EventScripts_High+3655)
    .addr .loword(EventScripts_High+3656)
    .addr .loword(EventScripts_High+3657)
    .addr .loword(EventScripts_High+3658)
    .addr .loword(EventScripts_High+3659)
    .addr .loword(EventScripts_High+3679)
    .addr .loword(EventScripts_High+3718)
    .addr .loword(EventScripts_High+3719)
    .addr .loword(EventScripts_High+3720)
    .addr .loword(EventScripts_High+3721)
    .addr .loword(EventScripts_High+3722)
    .addr .loword(EventScripts_High+3723)
    .addr .loword(EventScripts_High+3724)
    .addr .loword(EventScripts_High+3752)
    .addr .loword(EventScripts_High+3762)
    .addr .loword(EventScripts_High+3772)
    .addr .loword(EventScripts_High+3782)
    .addr .loword(EventScripts_High+3798)
    .addr .loword(EventScripts_High+3806)
    .addr .loword(EventScripts_High+3814)
    .addr .loword(EventScripts_High+3822)
    .addr .loword(EventScripts_High+3834)
    .addr .loword(EventScripts_High+3846)
    .addr .loword(EventScripts_High+3858)
    .addr .loword(EventScripts_High+3904)
    .addr .loword(EventScripts_High+3937)
    .addr .loword(EventScripts_High+3938)
    .addr .loword(EventScripts_High+3971)
    .addr .loword(EventScripts_High+3972)
    .addr .loword(EventScripts_High+3980)
    .addr .loword(EventScripts_High+3987)
    .addr .loword(EventScripts_High+3994)
    .addr .loword(EventScripts_High+4002)
    .addr .loword(EventScripts_High+4012)
    .addr .loword(EventScripts_High+4024)
    .addr .loword(EventScripts_High+4032)
    .addr .loword(EventScripts_High+4033)
    .addr .loword(EventScripts_High+4041)
    .addr .loword(EventScripts_High+5132)
    .addr .loword(EventScripts_High+5135)
    .addr .loword(EventScripts_High+5138)
    .addr .loword(EventScripts_High+5141)
    .addr .loword(EventScripts_High+5470)
    .addr .loword(EventScripts_High+5471)
    .addr .loword(EventScripts_High+5478)
    .addr .loword(EventScripts_High+5490)
    .addr .loword(EventScripts_High+5502)
    .addr .loword(EventScripts_High+5512)
    .addr .loword(EventScripts_High+5522)
    .addr .loword(EventScripts_High+5532)
    .addr .loword(EventScripts_High+5544)
    .addr .loword(EventScripts_High+5562)
    .addr .loword(EventScripts_High+5572)
    .addr .loword(EventScripts_High+5573)
    .addr .loword(EventScripts_High+5574)
    .addr .loword(EventScripts_High+5575)
    .addr .loword(EventScripts_High+5576)
    .addr .loword(EventScripts_High+5577)
    .addr .loword(EventScripts_High+5578)
    .addr .loword(EventScripts_High+5579)
    .addr .loword(EventScripts_High+5580)
    .addr .loword(EventScripts_High+5629)
    .addr .loword(EventScripts_High+5630)
    .addr .loword(EventScripts_High+5631)
    .addr .loword(EventScripts_High+5632)
    .addr .loword(EventScripts_High+5633)
    .addr .loword(EventScripts_High+5634)
    .addr .loword(EventScripts_High+5635)
    .addr .loword(EventScripts_High+5636)
    .addr .loword(EventScripts_High+5637)
    .addr .loword(EventScripts_High+5638)
    .addr .loword(EventScripts_High+5639)
    .addr .loword(EventScripts_High+5640)
    .addr .loword(EventScripts_High+5641)
    .addr .loword(EventScripts_High+5642)
    .addr .loword(EventScripts_High+5643)
    .addr .loword(EventScripts_High+5644)
    .addr .loword(EventScripts_High+5651)
    .addr .loword(EventScripts_High+5656)
    .addr .loword(EventScripts_High+5661)
    .addr .loword(EventScripts_High+5666)
    .addr .loword(EventScripts_High+5671)
    .addr .loword(EventScripts_High+5676)
    .addr .loword(EventScripts_High+5681)
    .addr .loword(EventScripts_High+5686)
    .addr .loword(EventScripts_High+5693)
    .addr .loword(EventScripts_High+5700)
    .addr .loword(EventScripts_High+5707)
    .addr .loword(EventScripts_High+5714)
    .addr .loword(EventScripts_High+5715)
    .addr .loword(EventScripts_High+5716)
    .addr .loword(EventScripts_High+5717)
    .addr .loword(EventScripts_High+5718)
    .addr .loword(EventScripts_High+5721)
    .addr .loword(EventScripts_High+5722)
    .addr .loword(EventScripts_High+5723)
    .addr .loword(EventScripts_High+5724)
    .addr .loword(EventScripts_High+5725)
    .addr .loword(EventScripts_High+5726)
    .addr .loword(EventScripts_High+5727)
    .addr .loword(EventScripts_High+5728)
    .addr .loword(EventScripts_High+5729)
    .addr .loword(EventScripts_High+5730)
    .addr .loword(EventScripts_High+5731)
    .addr .loword(EventScripts_High+5732)
    .addr .loword(EventScripts_High+5733)
    .addr .loword(EventScripts_High+5734)
    .addr .loword(EventScripts_High+5735)
    .addr .loword(EventScripts_High+5736)
    .addr .loword(EventScripts_High+5737)
    .addr .loword(EventScripts_High+5738)
    .addr .loword(EventScripts_High+5739)
    .addr .loword(EventScripts_High+5740)
    .addr .loword(EventScripts_High+5741)
    .addr .loword(EventScripts_High+5742)
    .addr .loword(EventScripts_High+5743)
    .addr .loword(EventScripts_High+5744)
    .addr .loword(EventScripts_High+5745)
    .addr .loword(EventScripts_High+5746)
    .addr .loword(EventScripts_High+5747)
    .addr .loword(EventScripts_High+5748)
    .addr .loword(EventScripts_High+5774)
    .addr .loword(EventScripts_High+5800)
    .addr .loword(EventScripts_High+5826)
    .addr .loword(EventScripts_High+5852)
    .addr .loword(EventScripts_High+5865)
    .addr .loword(EventScripts_High+5866)
    .addr .loword(EventScripts_High+5873)
    .addr .loword(EventScripts_High+5887)
    .addr .loword(EventScripts_High+5901)
    .addr .loword(EventScripts_High+5934)
    .addr .loword(EventScripts_High+6033)
    .addr .loword(EventScripts_High+6034)
    .addr .loword(EventScripts_High+6035)
    .addr .loword(EventScripts_High+6036)
    .addr .loword(EventScripts_High+6037)
    .addr .loword(EventScripts_High+6038)
    .addr .loword(EventScripts_High+6039)
    .addr .loword(EventScripts_High+6040)
    .addr .loword(EventScripts_High+6041)
    .addr .loword(EventScripts_High+6042)
    .addr .loword(EventScripts_High+6043)
    .addr .loword(EventScripts_High+6044)
    .addr .loword(EventScripts_High+6045)
    .addr .loword(EventScripts_High+6046)
    .addr .loword(EventScripts_High+6047)
    .addr .loword(EventScripts_High+6048)
    .addr .loword(EventScripts_High+6049)
    .addr .loword(EventScripts_High+6050)
    .addr .loword(EventScripts_High+6051)
    .addr .loword(EventScripts_High+6052)
    .addr .loword(EventScripts_High+6053)
    .addr .loword(EventScripts_High+6054)
    .addr .loword(EventScripts_High+6055)
    .addr .loword(EventScripts_High+6056)
    .addr .loword(EventScripts_High+6057)
    .addr .loword(EventScripts_High+6060)
    .addr .loword(EventScripts_High+6098)
    .addr .loword(EventScripts_High+6583)
    .addr .loword(EventScripts_High+6638)
    .addr .loword(EventScripts_High+6832)
    .addr .loword(EventScripts_High+6939)
    .addr .loword(EventScripts_High+7021)
    .addr .loword(EventScripts_High+7022)
    .addr .loword(EventScripts_High+7023)
    .addr .loword(EventScripts_High+7024)
    .addr .loword(EventScripts_High+7025)
    .addr .loword(EventScripts_High+7149)
    .addr .loword(EventScripts_High+7226)
    .addr .loword(EventScripts_High+7629)
    .addr .loword(EventScripts_High+7644)
    .addr .loword(EventScripts_High+7684)
    .addr .loword(EventScripts_High+7691)
    .addr .loword(EventScripts_High+7757)
    .addr .loword(EventScripts_High+7768)
    .addr .loword(EventScripts_High+7824)
    .addr .loword(EventScripts_High+8591)
    .addr .loword(EventScripts_High+8691)
    .addr .loword(EventScripts_High+8703)
    .addr .loword(EventScripts_High+9378)
    .addr .loword(EventScripts_High+9382)
    .addr .loword(EventScripts_High+9401)
    .addr .loword(EventScripts_High+9471)
    .addr .loword(EventScripts_High+9472)
    .addr .loword(EventScripts_High+9473)
    .addr .loword(EventScripts_High+9474)
    .addr .loword(EventScripts_High+9480)
    .addr .loword(EventScripts_High+9486)
    .addr .loword(EventScripts_High+9494)
    .addr .loword(EventScripts_High+9500)
    .addr .loword(EventScripts_High+9506)
    .addr .loword(EventScripts_High+9512)
    .addr .loword(EventScripts_High+9518)
    .addr .loword(EventScripts_High+9524)
    .addr .loword(EventScripts_High+9573)
    .addr .loword(EventScripts_High+9581)
    .addr .loword(EventScripts_High+9582)
    .addr .loword(EventScripts_High+9947)
    .addr .loword(EventScripts_High+9957)
    .addr .loword(EventScripts_High+10112)
    .addr .loword(EventScripts_High+10117)
    .addr .loword(EventScripts_High+10118)
    .addr .loword(EventScripts_High+10119)
    .addr .loword(EventScripts_High+10120)
    .addr .loword(EventScripts_High+10121)
    .addr .loword(EventScripts_High+10263)
    .addr .loword(EventScripts_High+10264)
    .addr .loword(EventScripts_High+10265)
    .addr .loword(EventScripts_High+10266)
    .addr .loword(EventScripts_High+10302)
    .addr .loword(EventScripts_High+10303)
    .addr .loword(EventScripts_High+10304)
    .addr .loword(EventScripts_High+10305)
    .addr .loword(EventScripts_High+10360)
    .addr .loword(EventScripts_High+10361)
    .addr .loword(EventScripts_High+10362)
    .addr .loword(EventScripts_High+10363)
    .addr .loword(EventScripts_High+10364)
    .addr .loword(EventScripts_High+10365)
    .addr .loword(EventScripts_High+10366)
    .addr .loword(EventScripts_High+10367)
    .addr .loword(EventScripts_High+11120)
    .addr .loword(EventScripts_High+12726)
    .addr .loword(EventScripts_High+14007)
    .addr .loword(EventScripts_High+14604)
    .addr .loword(EventScripts_High+15379)
    .addr .loword(EventScripts_High+15992)
    .addr .loword(EventScripts_High+16674)
    .addr .loword(EventScripts_High+16986)
    .addr .loword(EventScripts_High+18091)
    .addr .loword(EventScripts_High+18815)
    .addr .loword(EventScripts_High+19819)
    .addr .loword(EventScripts_High+19820)
    .addr .loword(EventScripts_High+19821)
    .addr .loword(EventScripts_High+19822)
    .addr .loword(EventScripts_High+19823)
    .addr .loword(EventScripts_High+19824)
    .addr .loword(EventScripts_High+19849)
    .addr .loword(EventScripts_High+19850)
    .addr .loword(EventScripts_High+19851)
    .addr .loword(EventScripts_High+19852)
    .addr .loword(EventScripts_High+19853)
    .addr .loword(EventScripts_High+19854)
    .addr .loword(EventScripts_High+19855)
    .addr .loword(EventScripts_High+19856)
    .addr .loword(EventScripts_High+19857)
    .addr .loword(EventScripts_High+19858)
    .addr .loword(EventScripts_High+19859)
    .addr .loword(EventScripts_High+19860)
    .addr .loword(EventScripts_High+19861)
    .addr .loword(EventScripts_High+22695)
    .addr .loword(EventScripts_High+22696)
    .addr .loword(EventScripts_High+22697)
    .addr .loword(EventScripts_High+22725)
    .addr .loword(EventScripts_High+22753)
    .addr .loword(EventScripts_High+22779)
    .addr .loword(EventScripts_High+22807)
    .addr .loword(EventScripts_High+22834)
    .addr .loword(EventScripts_High+22860)
    .addr .loword(EventScripts_High+22892)
    .addr .loword(EventScripts_High+22922)
    .addr .loword(EventScripts_High+22924)
    .addr .loword(EventScripts_High+22941)
    .addr .loword(EventScripts_High+22981)
    .addr .loword(EventScripts_High+22982)
    .addr .loword(EventScripts_High+22983)
    .addr .loword(EventScripts_High+22984)
    .addr .loword(EventScripts_High+22985)
    .addr .loword(EventScripts_High+22986)
    .addr .loword(EventScripts_High+22992)
    .addr .loword(EventScripts_High+23532)
    .addr .loword(EventScripts_High+23533)
    .addr .loword(EventScripts_High+23534)
    .addr .loword(EventScripts_High+23535)
    .addr .loword(EventScripts_High+23536)
    .addr .loword(EventScripts_High+23537)
    .addr .loword(EventScripts_High+23538)
    .addr .loword(EventScripts_High+23539)
    .addr .loword(EventScripts_High+23540)
    .addr .loword(EventScripts_High+23541)
    .addr .loword(EventScripts_High+23547)
    .addr .loword(EventScripts_High+23548)
    .addr .loword(EventScripts_High+23726)
    .addr .loword(EventScripts_High+23732)
    .addr .loword(EventScripts_High+23744)
    .addr .loword(EventScripts_High+23780)
    .addr .loword(EventScripts_High+23807)
    .addr .loword(EventScripts_High+23812)
    .addr .loword(EventScripts_High+23859)
    .addr .loword(EventScripts_High+23894)
    .addr .loword(EventScripts_High+23926)
    .addr .loword(EventScripts_High+24105)
    .addr .loword(EventScripts_High+24113)
    .addr .loword(EventScripts_High+24123)
    .addr .loword(EventScripts_High+24147)
    .addr .loword(EventScripts_High+24157)
    .addr .loword(EventScripts_High+24181)
    .addr .loword(EventScripts_High+24191)
    .addr .loword(EventScripts_High+24204)
    .addr .loword(EventScripts_High+24426)
    .addr .loword(EventScripts_High+24605)
    .addr .loword(EventScripts_High+24676)
    .addr .loword(EventScripts_High+24704)
    .addr .loword(EventScripts_High+25116)
    .addr .loword(EventScripts_High+25128)
    .addr .loword(EventScripts_High+25129)
    .addr .loword(EventScripts_High+25130)
    .addr .loword(EventScripts_High+25131)
    .addr .loword(EventScripts_High+25132)
    .addr .loword(EventScripts_High+25133)
    .addr .loword(EventScripts_High+25134)
    .addr .loword(EventScripts_High+25135)
    .addr .loword(EventScripts_High+25136)
    .addr .loword(EventScripts_High+25137)
    .addr .loword(EventScripts_High+25138)
    .addr .loword(EventScripts_High+25139)
    .addr .loword(EventScripts_High+25140)
    .addr .loword(EventScripts_High+25143)
    .addr .loword(EventScripts_High+25146)
    .addr .loword(EventScripts_High+25149)
    .addr .loword(EventScripts_High+25189)
    .addr .loword(EventScripts_High+25203)
    .addr .loword(EventScripts_High+25204)
    .addr .loword(EventScripts_High+25205)
    .addr .loword(EventScripts_High+25215)
    .addr .loword(EventScripts_High+25216)
    .addr .loword(EventScripts_High+25217)
    .addr .loword(EventScripts_High+25227)
    .addr .loword(EventScripts_High+25230)
    .addr .loword(EventScripts_High+25233)
    .addr .loword(EventScripts_High+25243)
    .addr .loword(EventScripts_High+25253)
    .addr .loword(EventScripts_High+25293)
    .addr .loword(EventScripts_High+25333)
    .addr .loword(EventScripts_High+25343)
    .addr .loword(EventScripts_High+25346)
    .addr .loword(EventScripts_High+25353)
    .addr .loword(EventScripts_High+25356)
    .addr .loword(EventScripts_High+25835)
    .addr .loword(EventScripts_High+25846)
    .addr .loword(EventScripts_High+25889)
    .addr .loword(EventScripts_High+26326)
    .addr .loword(EventScripts_High+26524)
    .addr .loword(EventScripts_High+26539)
    .addr .loword(EventScripts_High+26554)
    .addr .loword(EventScripts_High+26583)
    .addr .loword(EventScripts_High+26606)
    .addr .loword(EventScripts_High+27176)
    .addr .loword(EventScripts_High+27177)
    .addr .loword(EventScripts_High+27183)
    .addr .loword(EventScripts_High+27189)
    .addr .loword(EventScripts_High+27195)
    .addr .loword(EventScripts_High+27201)
    .addr .loword(EventScripts_High+27207)
    .addr .loword(EventScripts_High+27227)
    .addr .loword(EventScripts_High+27247)
    .addr .loword(EventScripts_High+27267)
    .addr .loword(EventScripts_High+27287)
    .addr .loword(EventScripts_High+27294)
    .addr .loword(EventScripts_High+27300)
    .addr .loword(EventScripts_High+27310)
    .addr .loword(EventScripts_High+27393)
    .addr .loword(EventScripts_High+27394)
    .addr .loword(EventScripts_High+27395)
    .addr .loword(EventScripts_High+27396)
    .addr .loword(EventScripts_High+27408)
    .addr .loword(EventScripts_High+27420)
    .addr .loword(EventScripts_High+27432)
    .addr .loword(EventScripts_High+27444)
    .addr .loword(EventScripts_High+27456)
    .addr .loword(EventScripts_High+27468)
    .addr .loword(EventScripts_High+27480)
    .addr .loword(EventScripts_High+27492)
    .addr .loword(EventScripts_High+27527)
    .addr .loword(EventScripts_High+27528)
    .addr .loword(EventScripts_High+27529)
    .addr .loword(EventScripts_High+27530)
    .addr .loword(EventScripts_High+27531)
    .addr .loword(EventScripts_High+27532)
    .addr .loword(EventScripts_High+27533)
    .addr .loword(EventScripts_High+27534)
    .addr .loword(EventScripts_High+27597)
    .addr .loword(EventScripts_High+28312)
    .addr .loword(EventScripts_High+28520)
    .addr .loword(EventScripts_High+28571)
    .addr .loword(EventScripts_High+28769)
    .addr .loword(EventScripts_High+28810)
    .addr .loword(EventScripts_High+29003)
    .addr .loword(EventScripts_High+29276)
    .addr .loword(EventScripts_High+29307)
    .addr .loword(EventScripts_High+29340)
    .addr .loword(EventScripts_High+29373)
    .addr .loword(EventScripts_High+29409)
    .addr .loword(EventScripts_High+29442)
    .addr .loword(EventScripts_High+29475)
    .addr .loword(EventScripts_High+29508)
    .addr .loword(EventScripts_High+29541)
    .addr .loword(EventScripts_High+29623)
    .addr .loword(EventScripts_High+29624)
    .addr .loword(EventScripts_High+30073)
    .addr .loword(EventScripts_High+30103)
    .addr .loword(EventScripts_High+30110)
    .addr .loword(EventScripts_High+30111)
    .addr .loword(EventScripts_High+30117)
    .addr .loword(EventScripts_High+30120)
    .addr .loword(EventScripts_High+30130)
    .addr .loword(EventScripts_High+30138)
    .addr .loword(EventScripts_High+30146)
    .addr .loword(EventScripts_High+30507)
    .addr .loword(EventScripts_High+30508)
    .addr .loword(EventScripts_High+30529)
    .addr .loword(EventScripts_High+30544)
    .addr .loword(EventScripts_High+30559)
    .addr .loword(EventScripts_High+30565)
    .addr .loword(EventScripts_High+30573)
    .addr .loword(EventScripts_High+30586)
    .addr .loword(EventScripts_High+30592)
    .addr .loword(EventScripts_High+30600)
    .addr .loword(EventScripts_High+30613)
    .addr .loword(EventScripts_High+30637)
    .addr .loword(EventScripts_High+30644)
    .addr .loword(EventScripts_High+30651)
    .addr .loword(EventScripts_High+30658)
    .addr .loword(EventScripts_High+30665)
    .addr .loword(EventScripts_High+30672)
    .addr .loword(EventScripts_High+30679)
    .addr .loword(EventScripts_High+30686)
    .addr .loword(EventScripts_High+30693)
    .addr .loword(EventScripts_High+30700)
    .addr .loword(EventScripts_High+30746)
    .addr .loword(EventScripts_High+30761)
    .addr .loword(EventScripts_High+30783)
    .addr .loword(EventScripts_High+30810)
    .addr .loword(EventScripts_High+30833)
    .addr .loword(EventScripts_High+30834)
    .addr .loword(EventScripts_High+30835)
    .addr .loword(EventScripts_High+30836)
    .addr .loword(EventScripts_High+30837)
    .addr .loword(EventScripts_High+30838)
    .addr .loword(EventScripts_High+30839)
    .addr .loword(EventScripts_High+30840)
    .addr .loword(EventScripts_High+30841)
    .addr .loword(EventScripts_High+30842)
    .addr .loword(EventScripts_High+30843)
    .addr .loword(EventScripts_High+30844)
    .addr .loword(EventScripts_High+30845)
    .addr .loword(EventScripts_High+30846)
    .addr .loword(EventScripts_High+30847)
    .addr .loword(EventScripts_High+30848)
    .addr .loword(EventScripts_High+30849)
    .addr .loword(EventScripts_High+30850)
    .addr .loword(EventScripts_High+30851)
    .addr .loword(EventScripts_High+30852)
    .addr .loword(EventScripts_High+30853)
    .addr .loword(EventScripts_High+30854)
    .addr .loword(EventScripts_High+30855)
    .addr .loword(EventScripts_High+30856)
    .addr .loword(EventScripts_High+30857)
    .addr .loword(EventScripts_High+30858)
    .addr .loword(EventScripts_High+30859)
    .addr .loword(EventScripts_High+30860)
    .addr .loword(EventScripts_High+30861)
    .addr .loword(EventScripts_High+30862)
    .addr .loword(EventScripts_High+30863)
    .addr .loword(EventScripts_High+30864)
    .addr .loword(EventScripts_High+30865)
    .addr .loword(EventScripts_High+30866)
    .addr .loword(EventScripts_High+30867)
    .addr .loword(EventScripts_High+30868)
    .addr .loword(EventScripts_High+30874)
    .addr .loword(EventScripts_High+30878)
    .addr .loword(EventScripts_High+30944)
    .addr .loword(EventScripts_High+31020)
    .addr .loword(EventScripts_High+31023)
    .addr .loword(EventScripts_High+31026)
    .addr .loword(EventScripts_High+31034)
    .addr .loword(EventScripts_High+31042)
    .addr .loword(EventScripts_High+31052)
    .addr .loword(EventScripts_High+31060)
    .addr .loword(EventScripts_High+31068)
    .addr .loword(EventScripts_High+31076)
    .addr .loword(EventScripts_High+31086)
    .addr .loword(EventScripts_High+31094)
    .addr .loword(EventScripts_High+31102)
    .addr .loword(EventScripts_High+31110)
    .addr .loword(EventScripts_High+31118)
    .addr .loword(EventScripts_High+31126)
    .addr .loword(EventScripts_High+31134)
    .addr .loword(EventScripts_High+31142)
    .addr .loword(EventScripts_High+31148)
    .addr .loword(EventScripts_High+31157)
    .addr .loword(EventScripts_High+31162)
    .addr .loword(EventScripts_High+31169)
    .addr .loword(EventScripts_High+31175)
    .addr .loword(EventScripts_High+31183)
    .addr .loword(EventScripts_High+31188)
    .addr .loword(EventScripts_High+31195)
    .addr .loword(EventScripts_High+31201)
    .addr .loword(EventScripts_High+31209)
    .addr .loword(EventScripts_High+31214)
    .addr .loword(EventScripts_High+31221)
    .addr .loword(EventScripts_High+34146)
    .addr .loword(EventScripts_High+34198)
    .addr .loword(EventScripts_High+34199)
    .addr .loword(EventScripts_High+34200)
    .addr .loword(EventScripts_High+34201)
    .addr .loword(EventScripts_High+34202)
    .addr .loword(EventScripts_High+34207)
    .addr .loword(EventScripts_High+34211)
    .addr .loword(EventScripts_High+34231)
    .addr .loword(EventScripts_High+34249)
    .addr .loword(EventScripts_High+34293)
    .addr .loword(EventScripts_High+34314)
    .addr .loword(EventScripts_High+34326)
    .addr .loword(EventScripts_High+34354)
    .addr .loword(EventScripts_High+34385)
    .addr .loword(EventScripts_High+34413)
    .addr .loword(EventScripts_High+34445)
    .addr .loword(EventScripts_High+34485)
    .addr .loword(EventScripts_High+34499)
    .addr .loword(EventScripts_High+34519)
    .addr .loword(EventScripts_High+34534)
    .addr .loword(EventScripts_High+34535)
    .addr .loword(EventScripts_High+34536)
    .addr .loword(EventScripts_High+34539)
    .addr .loword(EventScripts_High+34558)
    .addr .loword(EventScripts_High+34567)
    .addr .loword(EventScripts_High+34570)
    .addr .loword(EventScripts_High+34584)
    .addr .loword(EventScripts_High+34593)
    .addr .loword(EventScripts_High+34602)
    .addr .loword(EventScripts_High+34611)
    .addr .loword(EventScripts_High+34625)
    .addr .loword(EventScripts_High+34639)
    .addr .loword(EventScripts_High+34656)
    .addr .loword(EventScripts_High+34670)
    .addr .loword(EventScripts_High+34684)
    .addr .loword(EventScripts_High+34693)
    .addr .loword(EventScripts_High+34702)
    .addr .loword(EventScripts_High+34716)
    .addr .loword(EventScripts_High+34730)
    .addr .loword(EventScripts_High+34744)
    .addr .loword(EventScripts_High+34758)
    .addr .loword(EventScripts_High+34767)
    .addr .loword(EventScripts_High+34776)
    .addr .loword(EventScripts_High+34785)
    .addr .loword(EventScripts_High+34797)
    .addr .loword(EventScripts_High+34809)
    .addr .loword(EventScripts_High+34818)
    .addr .loword(EventScripts_High+34832)
    .addr .loword(EventScripts_High+34841)
    .addr .loword(EventScripts_High+34855)
    .addr .loword(EventScripts_High+34869)
    .addr .loword(EventScripts_High+34878)
    .addr .loword(EventScripts_High+34887)
    .addr .loword(EventScripts_High+34896)
    .addr .loword(EventScripts_High+34897)
    .addr .loword(EventScripts_High+34898)
    .addr .loword(EventScripts_High+34899)
    .addr .loword(EventScripts_High+34904)
    .addr .loword(EventScripts_High+34916)
    .addr .loword(EventScripts_High+34917)
    .addr .loword(EventScripts_High+34918)
    .addr .loword(EventScripts_High+34931)
    .addr .loword(EventScripts_High+34936)
    .addr .loword(EventScripts_High+34939)
    .addr .loword(EventScripts_High+34940)
    .addr .loword(EventScripts_High+34951)
    .addr .loword(EventScripts_High+34962)
    .addr .loword(EventScripts_High+34963)
    .addr .loword(EventScripts_High+35023)
    .addr .loword(EventScripts_High+35045)
    .addr .loword(EventScripts_High+35051)
    .addr .loword(EventScripts_High+35052)
    .addr .loword(EventScripts_High+35059)
    .addr .loword(EventScripts_High+35067)
    .addr .loword(EventScripts_High+35070)
    .addr .loword(EventScripts_High+35073)
    .addr .loword(EventScripts_High+35074)
    .addr .loword(EventScripts_High+35077)
    .addr .loword(EventScripts_High+35080)
    .addr .loword(EventScripts_High+35085)
    .addr .loword(EventScripts_High+35086)
    .addr .loword(EventScripts_High+35087)
    .addr .loword(EventScripts_High+35088)
    .addr .loword(EventScripts_High+35089)
    .addr .loword(EventScripts_High+35090)
    .addr .loword(EventScripts_High+35091)
    .addr .loword(EventScripts_High+35092)
    .addr .loword(EventScripts_High+35100)
    .addr .loword(EventScripts_High+35110)
    .addr .loword(EventScripts_High+35111)
    .addr .loword(EventScripts_High+35112)
    .addr .loword(EventScripts_High+35113)
    .addr .loword(EventScripts_High+35114)
    .addr .loword(EventScripts_High+35115)
    .addr .loword(EventScripts_High+35116)
    .addr .loword(EventScripts_High+35164)
    .addr .loword(EventScripts_High+35165)
    .addr .loword(EventScripts_High+35166)
    .addr .loword(EventScripts_High+35167)
    .addr .loword(EventScripts_High+35168)
    .addr .loword(EventScripts_High+35169)
    .addr .loword(EventScripts_High+35170)
    .addr .loword(EventScripts_High+35255)
    .addr .loword(EventScripts_High+35267)
    .addr .loword(EventScripts_High+35286)
    .addr .loword(EventScripts_High+35291)
    .addr .loword(EventScripts_High+35305)
    .addr .loword(EventScripts_High+35319)
    .addr .loword(EventScripts_High+35333)
    .addr .loword(EventScripts_High+35336)
    .addr .loword(EventScripts_High+35350)
    .addr .loword(EventScripts_High+35368)
    .addr .loword(EventScripts_High+35409)
    .addr .loword(EventScripts_High+35427)
    .addr .loword(EventScripts_High+35496)
    .addr .loword(EventScripts_High+35567)
    .addr .loword(EventScripts_High+36316)
    .addr .loword(EventScripts_High+36348)
    .addr .loword(EventScripts_High+36409)
    .addr .loword(EventScripts_High+36415)
    .addr .loword(EventScripts_High+36421)
    .addr .loword(EventScripts_High+36427)
    .addr .loword(EventScripts_High+36433)
    .addr .loword(EventScripts_High+36439)
    .addr .loword(EventScripts_High+36445)
    .addr .loword(EventScripts_High+36451)
    .addr .loword(EventScripts_High+36457)
    .addr .loword(EventScripts_High+36458)
    .addr .loword(EventScripts_High+36459)
    .addr .loword(EventScripts_High+36460)
    .addr .loword(EventScripts_High+36461)
    .addr .loword(EventScripts_High+36462)
    .addr .loword(EventScripts_High+36463)
    .addr .loword(EventScripts_High+36492)
    .addr .loword(EventScripts_High+36519)
    .addr .loword(EventScripts_High+36531)
    .addr .loword(EventScripts_High+36540)
    .addr .loword(EventScripts_High+36549)
    .addr .loword(EventScripts_High+36558)
    .addr .loword(EventScripts_High+36567)
    .addr .loword(EventScripts_High+36576)
    .addr .loword(EventScripts_High+36585)
    .addr .loword(EventScripts_High+36626)
    .addr .loword(EventScripts_High+36635)
    .addr .loword(EventScripts_High+36675)
    .addr .loword(EventScripts_High+36684)
    .addr .loword(EventScripts_High+36693)
    .addr .loword(EventScripts_High+36702)
    .addr .loword(EventScripts_High+36711)
    .addr .loword(EventScripts_High+36720)
    .addr .loword(EventScripts_High+36729)
    .addr .loword(EventScripts_High+36738)
    .addr .loword(EventScripts_High+36747)
    .addr .loword(EventScripts_High+36756)
    .addr .loword(EventScripts_High+36765)
    .addr .loword(EventScripts_High+36774)
    .addr .loword(EventScripts_High+36783)
    .addr .loword(EventScripts_High+36792)
    .addr .loword(EventScripts_High+36801)
    .addr .loword(EventScripts_High+36810)
    .addr .loword(EventScripts_High+36819)
    .addr .loword(EventScripts_High+36828)
    .addr .loword(EventScripts_High+36837)
    .addr .loword(EventScripts_High+36846)
    .addr .loword(EventScripts_High+36855)
    .addr .loword(EventScripts_High+36864)
    .addr .loword(EventScripts_High+36873)
    .addr .loword(EventScripts_High+36874)
    .addr .loword(EventScripts_High+36875)
    .addr .loword(EventScripts_High+36876)
    .addr .loword(EventScripts_High+36877)
    .addr .loword(EventScripts_High+36878)
    .addr .loword(EventScripts_High+36879)
    .addr .loword(EventScripts_High+36880)
    .addr .loword(EventScripts_High+36881)
    .addr .loword(EventScripts_High+36882)
    .addr .loword(EventScripts_High+36883)
    .addr .loword(EventScripts_High+36884)
    .addr .loword(EventScripts_High+36885)
    .addr .loword(EventScripts_High+36886)
    .addr .loword(EventScripts_High+36887)
    .addr .loword(EventScripts_High+36888)
    .addr .loword(EventScripts_High+36889)
    .addr .loword(EventScripts_High+36895)
    .addr .loword(EventScripts_High+36901)
    .addr .loword(EventScripts_High+36907)
    .addr .loword(EventScripts_High+36913)
    .addr .loword(EventScripts_High+36919)
    .addr .loword(EventScripts_High+36925)
    .addr .loword(EventScripts_High+36933)
    .addr .loword(EventScripts_High+36941)
    .addr .loword(EventScripts_High+36949)
    .addr .loword(EventScripts_High+36950)
    .addr .loword(EventScripts_High+36951)
    .addr .loword(EventScripts_High+36952)
    .addr .loword(EventScripts_High+36953)
    .addr .loword(EventScripts_High+36954)
    .addr .loword(EventScripts_High+36955)
    .addr .loword(EventScripts_High+36956)
    .addr .loword(EventScripts_High+36957)
    .addr .loword(EventScripts_High+36958)
    .addr .loword(EventScripts_High+36959)
    .addr .loword(EventScripts_High+36960)
    .addr .loword(EventScripts_High+36961)
    .addr .loword(EventScripts_High+36962)
    .addr .loword(EventScripts_High+36963)
    .addr .loword(EventScripts_High+36975)
    .addr .loword(EventScripts_High+36984)
    .addr .loword(EventScripts_High+36997)
    .addr .loword(EventScripts_High+37009)
    .addr .loword(EventScripts_High+37017)
    .addr .loword(EventScripts_High+37023)
    .addr .loword(EventScripts_High+37029)
    .addr .loword(EventScripts_High+37037)
    .addr .loword(EventScripts_High+37043)
    .addr .loword(EventScripts_High+37062)
    .addr .loword(EventScripts_High+37067)
    .addr .loword(EventScripts_High+37068)
    .addr .loword(EventScripts_High+37069)
    .addr .loword(EventScripts_High+37070)
    .addr .loword(EventScripts_High+37071)
    .addr .loword(EventScripts_High+37072)
    .addr .loword(EventScripts_High+37082)
    .addr .loword(EventScripts_High+37089)
    .addr .loword(EventScripts_High+37094)
    .addr .loword(EventScripts_High+37110)
    .addr .loword(EventScripts_High+37113)
    .addr .loword(EventScripts_High+37116)
    .addr .loword(EventScripts_High+37126)
    .addr .loword(EventScripts_High+37140)
    .addr .loword(EventScripts_High+37149)
    .addr .loword(EventScripts_High+37163)
    .addr .loword(EventScripts_High+37172)
    .addr .loword(EventScripts_High+37182)
    .addr .loword(EventScripts_High+37185)
    .addr .loword(EventScripts_High+37190)
    .addr .loword(EventScripts_High+37195)
    .addr .loword(EventScripts_High+37203)
    .addr .loword(EventScripts_High+37215)
    .addr .loword(EventScripts_High+37227)
    .addr .loword(EventScripts_High+37247)
    .addr .loword(EventScripts_High+37267)
    .addr .loword(EventScripts_High+37306)
    .addr .loword(EventScripts_High+37317)
    .addr .loword(EventScripts_High+37328)
    .addr .loword(EventScripts_High+37339)
    .addr .loword(EventScripts_High+37350)
    .addr .loword(EventScripts_High+37368)
    .addr .loword(EventScripts_High+37386)
    .addr .loword(EventScripts_High+37404)
    .addr .loword(EventScripts_High+37422)
    .addr .loword(EventScripts_High+37425)
    .addr .loword(EventScripts_High+37429)
    .addr .loword(EventScripts_High+37443)
    .addr .loword(EventScripts_High+37454)
    .addr .loword(EventScripts_High+37469)
    .addr .loword(EventScripts_High+37498)
    .addr .loword(EventScripts_High+37507)
    .addr .loword(EventScripts_High+37533)
    .addr .loword(EventScripts_High+37551)
    .addr .loword(EventScripts_High+37569)
    .addr .loword(EventScripts_High+37587)
    .addr .loword(EventScripts_High+37591)
    .addr .loword(EventScripts_High+37597)
    .addr .loword(EventScripts_High+37603)
    .addr .loword(EventScripts_High+37609)
    .addr .loword(EventScripts_High+37615)
    .addr .loword(EventScripts_High+37621)
    .addr .loword(EventScripts_High+37627)
    .addr .loword(EventScripts_High+37633)
    .addr .loword(EventScripts_High+37639)
    .addr .loword(EventScripts_High+37645)
    .addr .loword(EventScripts_High+37651)
    .addr .loword(EventScripts_High+37657)
    .addr .loword(EventScripts_High+37663)
    .addr .loword(EventScripts_High+37669)
    .addr .loword(EventScripts_High+37675)
    .addr .loword(EventScripts_High+37681)
    .addr .loword(EventScripts_High+37687)
    .addr .loword(EventScripts_High+37693)
    .addr .loword(EventScripts_High+37699)
    .addr .loword(EventScripts_High+37706)
    .addr .loword(EventScripts_High+37712)
    .addr .loword(EventScripts_High+37718)
    .addr .loword(EventScripts_High+37724)
    .addr .loword(EventScripts_High+37730)
    .addr .loword(EventScripts_High+37736)
    .addr .loword(EventScripts_High+37742)
    .addr .loword(EventScripts_High+37748)
    .addr .loword(EventScripts_High+37754)
    .addr .loword(EventScripts_High+37760)
    .addr .loword(EventScripts_High+37766)
    .addr .loword(EventScripts_High+37772)
    .addr .loword(EventScripts_High+37779)
    .addr .loword(EventScripts_High+37785)
    .addr .loword(EventScripts_High+37791)
    .addr .loword(EventScripts_High+37798)
    .addr .loword(EventScripts_High+37804)
    .addr .loword(EventScripts_High+37810)
    .addr .loword(EventScripts_High+37816)
    .addr .loword(EventScripts_High+37822)
    .addr .loword(EventScripts_High+37828)
    .addr .loword(EventScripts_High+37834)
    .addr .loword(EventScripts_High+37841)
    .addr .loword(EventScripts_High+37847)
    .addr .loword(EventScripts_High+37853)
    .addr .loword(EventScripts_High+37859)
    .addr .loword(EventScripts_High+37866)
    .addr .loword(EventScripts_High+37873)
    .addr .loword(EventScripts_High+37879)
    .addr .loword(EventScripts_High+37886)
    .addr .loword(EventScripts_High+37893)
    .addr .loword(EventScripts_High+37900)
    .addr .loword(EventScripts_High+37907)
    .addr .loword(EventScripts_High+37914)
    .addr .loword(EventScripts_High+37921)
    .addr .loword(EventScripts_High+37927)
    .addr .loword(EventScripts_High+37934)
    .addr .loword(EventScripts_High+37941)
    .addr .loword(EventScripts_High+37948)
    .addr .loword(EventScripts_High+37955)
    .addr .loword(EventScripts_High+37962)
    .addr .loword(EventScripts_High+37963)
    .addr .loword(EventScripts_High+37964)
    .addr .loword(EventScripts_High+37971)
    .addr .loword(EventScripts_High+37980)
    .addr .loword(EventScripts_High+37987)
    .addr .loword(EventScripts_High+37988)
    .addr .loword(EventScripts_High+37989)
    .addr .loword(EventScripts_High+37990)
    .addr .loword(EventScripts_High+37991)
    .addr .loword(EventScripts_High+37992)
    .addr .loword(EventScripts_High+37993)
    .addr .loword(EventScripts_High+37994)
    .addr .loword(EventScripts_High+37995)
    .addr .loword(EventScripts_High+38002)
    .addr .loword(EventScripts_High+38009)
    .addr .loword(EventScripts_High+38016)
    .addr .loword(EventScripts_High+38017)
    .addr .loword(EventScripts_High+38018)
    .addr .loword(EventScripts_High+38019)
    .addr .loword(EventScripts_High+38020)
    .addr .loword(EventScripts_High+38021)
    .addr .loword(EventScripts_High+38022)
    .addr .loword(EventScripts_High+38023)
    .addr .loword(EventScripts_High+38024)
    .addr .loword(EventScripts_High+38025)
    .addr .loword(EventScripts_High+38026)
    .addr .loword(EventScripts_High+38027)
    .addr .loword(EventScripts_High+38028)
    .addr .loword(EventScripts_High+38029)
    .addr .loword(EventScripts_High+38030)
    .addr .loword(EventScripts_High+38031)
    .addr .loword(EventScripts_High+38032)
    .addr .loword(EventScripts_High+38033)
    .addr .loword(EventScripts_High+38034)
    .addr .loword(EventScripts_High+38035)
    .addr .loword(EventScripts_High+38036)
    .addr .loword(EventScripts_High+38037)
    .addr .loword(EventScripts_High+38038)
    .addr .loword(EventScripts_High+38039)
    .addr .loword(EventScripts_High+38040)
    .addr .loword(EventScripts_High+38041)
    .addr .loword(EventScripts_High+38042)
    .addr .loword(EventScripts_High+38043)
    .addr .loword(EventScripts_High+38044)
    .addr .loword(EventScripts_High+38045)
    .addr .loword(EventScripts_High+38046)
    .addr .loword(EventScripts_High+38047)
    .addr .loword(EventScripts_High+38048)
    .addr .loword(EventScripts_High+38049)
    .addr .loword(EventScripts_High+38050)
    .addr .loword(EventScripts_High+38051)
    .addr .loword(EventScripts_High+38052)
    .addr .loword(EventScripts_High+38053)
    .addr .loword(EventScripts_High+38054)
    .addr .loword(EventScripts_High+38055)
    .addr .loword(EventScripts_High+38056)
    .addr .loword(EventScripts_High+38057)
    .addr .loword(EventScripts_High+38058)
    .addr .loword(EventScripts_High+38059)
    .addr .loword(EventScripts_High+38060)
    .addr .loword(EventScripts_High+38061)
    .addr .loword(EventScripts_High+38062)
    .addr .loword(EventScripts_High+38063)
    .addr .loword(EventScripts_High+38064)
    .addr .loword(EventScripts_High+38065)
    .addr .loword(EventScripts_High+38066)
    .addr .loword(EventScripts_High+38067)
    .addr .loword(EventScripts_High+38068)
    .addr .loword(EventScripts_High+38069)
    .addr .loword(EventScripts_High+38115)
    .addr .loword(EventScripts_High+38161)
    .addr .loword(EventScripts_High+38168)
    .addr .loword(EventScripts_High+38175)
    .addr .loword(EventScripts_High+38182)
    .addr .loword(EventScripts_High+38189)
    .addr .loword(EventScripts_High+38196)
    .addr .loword(EventScripts_High+38209)
    .addr .loword(EventScripts_High+38216)
    .addr .loword(EventScripts_High+38223)
    .addr .loword(EventScripts_High+38230)
    .addr .loword(EventScripts_High+38237)
    .addr .loword(EventScripts_High+38244)
    .addr .loword(EventScripts_High+38251)
    .addr .loword(EventScripts_High+38258)
    .addr .loword(EventScripts_High+38265)
    .addr .loword(EventScripts_High+38272)
    .addr .loword(EventScripts_High+38279)
    .addr .loword(EventScripts_High+38286)
    .addr .loword(EventScripts_High+38293)
    .addr .loword(EventScripts_High+38300)
    .addr .loword(EventScripts_High+38307)
    .addr .loword(EventScripts_High+38328)
    .addr .loword(EventScripts_High+38335)
    .addr .loword(EventScripts_High+38342)
    .addr .loword(EventScripts_High+38349)
    .addr .loword(EventScripts_High+38356)
    .addr .loword(EventScripts_High+38363)
    .addr .loword(EventScripts_High+38370)
    .addr .loword(EventScripts_High+38377)
    .addr .loword(EventScripts_High+38384)
    .addr .loword(EventScripts_High+38391)
    .addr .loword(EventScripts_High+38398)
    .addr .loword(EventScripts_High+38399)
    .addr .loword(EventScripts_High+38400)
    .addr .loword(EventScripts_High+38401)
    .addr .loword(EventScripts_High+38402)
    .addr .loword(EventScripts_High+38403)
    .addr .loword(EventScripts_High+38404)
    .addr .loword(EventScripts_High+38405)
    .addr .loword(EventScripts_High+38406)
    .addr .loword(EventScripts_High+38407)
    .addr .loword(EventScripts_High+38408)
    .addr .loword(EventScripts_High+38409)
    .addr .loword(EventScripts_High+38410)
    .addr .loword(EventScripts_High+38411)
    .addr .loword(EventScripts_High+38412)
    .addr .loword(EventScripts_High+38413)
    .addr .loword(EventScripts_High+38414)
    .addr .loword(EventScripts_High+38415)
    .addr .loword(EventScripts_High+38416)
    .addr .loword(EventScripts_High+38417)
    .addr .loword(EventScripts_High+38418)
    .addr .loword(EventScripts_High+38419)
    .addr .loword(EventScripts_High+38420)
    .addr .loword(EventScripts_High+38421)
    .addr .loword(EventScripts_High+38422)
    .addr .loword(EventScripts_High+38423)
    .addr .loword(EventScripts_High+38424)
    .addr .loword(EventScripts_High+38425)
    .addr .loword(EventScripts_High+38426)
    .addr .loword(EventScripts_High+38427)
    .addr .loword(EventScripts_High+38428)
    .addr .loword(EventScripts_High+38429)
    .addr .loword(EventScripts_High+38438)
    .addr .loword(EventScripts_High+38447)
    .addr .loword(EventScripts_High+38454)
    .addr .loword(EventScripts_High+38461)
    .addr .loword(EventScripts_High+38468)
    .addr .loword(EventScripts_High+38477)
    .addr .loword(EventScripts_High+38486)
    .addr .loword(EventScripts_High+38493)
    .addr .loword(EventScripts_High+38500)
    .addr .loword(EventScripts_High+38507)
    .addr .loword(EventScripts_High+38514)
    .addr .loword(EventScripts_High+38521)
    .addr .loword(EventScripts_High+38528)
    .addr .loword(EventScripts_High+38535)
    .addr .loword(EventScripts_High+38542)
    .addr .loword(EventScripts_High+38549)
    .addr .loword(EventScripts_High+38556)
    .addr .loword(EventScripts_High+38563)
    .addr .loword(EventScripts_High+38570)
    .addr .loword(EventScripts_High+38577)
    .addr .loword(EventScripts_High+38586)
    .addr .loword(EventScripts_High+38595)
    .addr .loword(EventScripts_High+38602)
    .addr .loword(EventScripts_High+38609)
    .addr .loword(EventScripts_High+38616)
    .addr .loword(EventScripts_High+38623)
    .addr .loword(EventScripts_High+38630)
    .addr .loword(EventScripts_High+38637)
    .addr .loword(EventScripts_High+38644)
    .addr .loword(EventScripts_High+38651)
    .addr .loword(EventScripts_High+38658)
    .addr .loword(EventScripts_High+38659)
    .addr .loword(EventScripts_High+38660)
    .addr .loword(EventScripts_High+38661)
    .addr .loword(EventScripts_High+38662)
    .addr .loword(EventScripts_High+38663)
    .addr .loword(EventScripts_High+38664)
    .addr .loword(EventScripts_High+38665)
    .addr .loword(EventScripts_High+38666)
    .addr .loword(EventScripts_High+38667)
    .addr .loword(EventScripts_High+38668)
    .addr .loword(EventScripts_High+38669)
    .addr .loword(EventScripts_High+38670)
    .addr .loword(EventScripts_High+38671)
    .addr .loword(EventScripts_High+38672)
    .addr .loword(EventScripts_High+38673)
    .addr .loword(EventScripts_High+38674)
    .addr .loword(EventScripts_High+38675)
    .addr .loword(EventScripts_High+38676)
    .addr .loword(EventScripts_High+38677)
    .addr .loword(EventScripts_High+38678)
    .addr .loword(EventScripts_High+38682)
    .addr .loword(EventScripts_High+38687)
    .addr .loword(EventScripts_High+38692)
    .addr .loword(EventScripts_High+38697)
    .addr .loword(EventScripts_High+38702)
    .addr .loword(EventScripts_High+38801)
    .addr .loword(EventScripts_High+38808)
    .addr .loword(EventScripts_High+38819)
    .addr .loword(EventScripts_High+38830)
    .addr .loword(EventScripts_High+38831)
    .addr .loword(EventScripts_High+38943)
    .addr .loword(EventScripts_High+39051)
    .addr .loword(EventScripts_High+39137)
    .addr .loword(EventScripts_High+39149)
    .addr .loword(EventScripts_High+39161)
    .addr .loword(EventScripts_High+39172)
    .addr .loword(EventScripts_High+39184)
    .addr .loword(EventScripts_High+39193)
    .addr .loword(EventScripts_High+39202)
    .addr .loword(EventScripts_High+39209)
    .addr .loword(EventScripts_High+39220)
    .addr .loword(EventScripts_High+39234)
    .addr .loword(EventScripts_High+39244)
    .addr .loword(EventScripts_High+39251)
    .addr .loword(EventScripts_High+39262)
    .addr .loword(EventScripts_High+39271)
    .addr .loword(EventScripts_High+39280)
    .addr .loword(EventScripts_High+39290)
    .addr .loword(EventScripts_High+39302)
    .addr .loword(EventScripts_High+39315)
    .addr .loword(EventScripts_High+39326)
    .addr .loword(EventScripts_High+39336)
    .addr .loword(EventScripts_High+39348)
    .addr .loword(EventScripts_High+39356)
    .addr .loword(EventScripts_High+39370)
    .addr .loword(EventScripts_High+39378)
    .addr .loword(EventScripts_High+39387)
    .addr .loword(EventScripts_High+39399)
    .addr .loword(EventScripts_High+39412)
    .addr .loword(EventScripts_High+39424)
    .addr .loword(EventScripts_High+39435)
    .addr .loword(EventScripts_High+39447)
    .addr .loword(EventScripts_High+39459)
    .addr .loword(EventScripts_High+39472)
    .addr .loword(EventScripts_High+39478)
    .addr .loword(EventScripts_High+39489)
    .addr .loword(EventScripts_High+39500)
    .addr .loword(EventScripts_High+39505)
    .addr .loword(EventScripts_High+39516)
    .addr .loword(EventScripts_High+39526)
    .addr .loword(EventScripts_High+39537)
    .addr .loword(EventScripts_High+39550)
    .addr .loword(EventScripts_High+39562)
    .addr .loword(EventScripts_High+39574)
    .addr .loword(EventScripts_High+39588)
    .addr .loword(EventScripts_High+39594)
    .addr .loword(EventScripts_High+39601)
    .addr .loword(EventScripts_High+39611)
    .addr .loword(EventScripts_High+39619)
    .addr .loword(EventScripts_High+39624)
    .addr .loword(EventScripts_High+39630)
    .addr .loword(EventScripts_High+39636)
    .addr .loword(EventScripts_High+39643)
    .addr .loword(EventScripts_High+39657)
    .addr .loword(EventScripts_High+39669)
    .addr .loword(EventScripts_High+39682)
    .addr .loword(EventScripts_High+39694)
    .addr .loword(EventScripts_High+39706)
    .addr .loword(EventScripts_High+39717)
    .addr .loword(EventScripts_High+39731)
    .addr .loword(EventScripts_High+39744)
    .addr .loword(EventScripts_High+39755)
    .addr .loword(EventScripts_High+39767)
    .addr .loword(EventScripts_High+39779)
    .addr .loword(EventScripts_High+39792)
    .addr .loword(EventScripts_High+39801)
    .addr .loword(EventScripts_High+39811)
    .addr .loword(EventScripts_High+39820)
    .addr .loword(EventScripts_High+39832)
    .addr .loword(EventScripts_High+39846)
    .addr .loword(EventScripts_High+39857)
    .addr .loword(EventScripts_High+39868)
    .addr .loword(EventScripts_High+39877)
    .addr .loword(EventScripts_High+39887)
    .addr .loword(EventScripts_High+39898)
    .addr .loword(EventScripts_High+39909)
    .addr .loword(EventScripts_High+39921)
    .addr .loword(EventScripts_High+39931)
    .addr .loword(EventScripts_High+39941)
    .addr .loword(EventScripts_High+39950)
    .addr .loword(EventScripts_High+39956)
    .addr .loword(EventScripts_High+39968)
    .addr .loword(EventScripts_High+39983)
    .addr .loword(EventScripts_High+39992)
    .addr .loword(EventScripts_High+40000)
    .addr .loword(EventScripts_High+40014)
    .addr .loword(EventScripts_High+40026)
    .addr .loword(EventScripts_High+40039)
    .addr .loword(EventScripts_High+40054)
    .addr .loword(EventScripts_High+40059)
    .addr .loword(EventScripts_High+40070)
    .addr .loword(EventScripts_High+40084)
    .addr .loword(EventScripts_High+40095)
    .addr .loword(EventScripts_High+40109)
    .addr .loword(EventScripts_High+40122)
    .addr .loword(EventScripts_High+40135)
    .addr .loword(EventScripts_High+40148)
    .addr .loword(EventScripts_High+40160)
    .addr .loword(EventScripts_High+40173)
    .addr .loword(EventScripts_High+40183)
    .addr .loword(EventScripts_High+40192)
    .addr .loword(EventScripts_High+40202)
    .addr .loword(EventScripts_High+40214)
    .addr .loword(EventScripts_High+40224)
    .addr .loword(EventScripts_High+40233)
    .addr .loword(EventScripts_High+40242)
    .addr .loword(EventScripts_High+40256)
    .addr .loword(EventScripts_High+40266)
    .addr .loword(EventScripts_High+40274)
    .addr .loword(EventScripts_High+40289)
    .addr .loword(EventScripts_High+40300)
    .addr .loword(EventScripts_High+40312)
    .addr .loword(EventScripts_High+40326)
    .addr .loword(EventScripts_High+40334)
    .addr .loword(EventScripts_High+40343)
    .addr .loword(EventScripts_High+40357)
    .addr .loword(EventScripts_High+40367)
    .addr .loword(EventScripts_High+40375)
    .addr .loword(EventScripts_High+40389)
    .addr .loword(EventScripts_High+40402)
    .addr .loword(EventScripts_High+40415)
    .addr .loword(EventScripts_High+40426)
    .addr .loword(EventScripts_High+40440)
    .addr .loword(EventScripts_High+40452)
    .addr .loword(EventScripts_High+40462)
    .addr .loword(EventScripts_High+40472)
    .addr .loword(EventScripts_High+40481)
    .addr .loword(EventScripts_High+40493)
    .addr .loword(EventScripts_High+40504)
    .addr .loword(EventScripts_High+40514)
    .addr .loword(EventScripts_High+40524)
    .addr .loword(EventScripts_High+40534)
    .addr .loword(EventScripts_High+40547)
    .addr .loword(EventScripts_High+40559)
    .addr .loword(EventScripts_High+40572)
    .addr .loword(EventScripts_High+40582)
    .addr .loword(EventScripts_High+40590)
    .addr .loword(EventScripts_High+40601)
    .addr .loword(EventScripts_High+40614)
    .addr .loword(EventScripts_High+40626)
    .addr .loword(EventScripts_High+40636)
    .addr .loword(EventScripts_High+40648)
    .addr .loword(EventScripts_High+40663)
    .addr .loword(EventScripts_High+40675)
    .addr .loword(EventScripts_High+40688)
    .addr .loword(EventScripts_High+40701)
    .addr .loword(EventScripts_High+40704)
    .addr .loword(EventScripts_High+40713)
    .addr .loword(EventScripts_High+40726)
    .addr .loword(EventScripts_High+40737)
    .addr .loword(EventScripts_High+40748)
    .addr .loword(EventScripts_High+40759)
    .addr .loword(EventScripts_High+40773)
    .addr .loword(EventScripts_High+40788)
    .addr .loword(EventScripts_High+40800)
    .addr .loword(EventScripts_High+40812)
    .addr .loword(EventScripts_High+40822)
    .addr .loword(EventScripts_High+40833)
    .addr .loword(EventScripts_High+40846)
    .addr .loword(EventScripts_High+40860)
    .addr .loword(EventScripts_High+40874)
    .addr .loword(EventScripts_High+40886)
    .addr .loword(EventScripts_High+40898)
    .addr .loword(EventScripts_High+40908)
    .addr .loword(EventScripts_High+40921)
    .addr .loword(EventScripts_High+40932)
    .addr .loword(EventScripts_High+40945)
    .addr .loword(EventScripts_High+40953)
    .addr .loword(EventScripts_High+40967)
    .addr .loword(EventScripts_High+40977)
    .addr .loword(EventScripts_High+40989)
    .addr .loword(EventScripts_High+41004)
    .addr .loword(EventScripts_High+41016)
    .addr .loword(EventScripts_High+41028)
    .addr .loword(EventScripts_High+41039)
    .addr .loword(EventScripts_High+41051)
    .addr .loword(EventScripts_High+41062)
    .addr .loword(EventScripts_High+41076)
    .addr .loword(EventScripts_High+41088)
    .addr .loword(EventScripts_High+41100)
    .addr .loword(EventScripts_High+41114)
    .addr .loword(EventScripts_High+41123)
    .addr .loword(EventScripts_High+41136)
    .addr .loword(EventScripts_High+41148)
    .addr .loword(EventScripts_High+41161)
    .addr .loword(EventScripts_High+41172)
    .addr .loword(EventScripts_High+41184)
    .addr .loword(EventScripts_High+41194)
    .addr .loword(EventScripts_High+41195)
    .addr .loword(EventScripts_High+41201)
    .addr .loword(EventScripts_High+41211)
    .addr .loword(EventScripts_High+41221)
    .addr .loword(EventScripts_High+41235)
    .addr .loword(EventScripts_High+41248)
    .addr .loword(EventScripts_High+41262)
    .addr .loword(EventScripts_High+41273)
    .addr .loword(EventScripts_High+41286)
    .addr .loword(EventScripts_High+41298)
    .addr .loword(EventScripts_High+41311)
    .addr .loword(EventScripts_High+41318)
    .addr .loword(EventScripts_High+41320)
    .addr .loword(EventScripts_High+41332)
    .addr .loword(EventScripts_High+41342)
    .addr .loword(EventScripts_High+41349)
    .addr .loword(EventScripts_High+41368)
    .addr .loword(EventScripts_High+41380)
    .addr .loword(EventScripts_High+41396)
    .addr .loword(EventScripts_High+41408)
    .addr .loword(EventScripts_High+41414)
    .addr .loword(EventScripts_High+41418)
    .addr .loword(EventScripts_High+41425)
    .addr .loword(EventScripts_High+41434)
    .addr .loword(EventScripts_High+41443)
    .addr .loword(EventScripts_High+41455)
    .addr .loword(EventScripts_High+41464)
    .addr .loword(EventScripts_High+41471)
    .addr .loword(EventScripts_High+41482)
    .addr .loword(EventScripts_High+41490)
    .addr .loword(EventScripts_High+41501)
    .addr .loword(EventScripts_High+41509)
    .addr .loword(EventScripts_High+41514)
    .addr .loword(EventScripts_High+41521)
    .addr .loword(EventScripts_High+41532)
    .addr .loword(EventScripts_High+41545)
    .addr .loword(EventScripts_High+41555)
    .addr .loword(EventScripts_High+41565)
    .addr .loword(EventScripts_High+41573)
    .addr .loword(EventScripts_High+41582)
    .addr .loword(EventScripts_High+41589)
    .addr .loword(EventScripts_High+41601)
    .addr .loword(EventScripts_High+41610)
    .addr .loword(EventScripts_High+41622)
    .addr .loword(EventScripts_High+41630)
    .addr .loword(EventScripts_High+41643)
    .addr .loword(EventScripts_High+41656)
    .addr .loword(EventScripts_High+41669)
    .addr .loword(EventScripts_High+41680)
    .addr .loword(EventScripts_High+41687)
    .addr .loword(EventScripts_High+41698)
    .addr .loword(EventScripts_High+41706)
    .addr .loword(EventScripts_High+41716)
    .addr .loword(EventScripts_High+41725)
    .addr .loword(EventScripts_High+41735)
    .addr .loword(EventScripts_High+41746)
    .addr .loword(EventScripts_High+41757)
    .addr .loword(EventScripts_High+41769)
    .addr .loword(EventScripts_High+41782)
    .addr .loword(EventScripts_High+41794)
    .addr .loword(EventScripts_High+41803)
    .addr .loword(EventScripts_High+41812)
    .addr .loword(EventScripts_High+41822)
    .addr .loword(EventScripts_High+41831)
    .addr .loword(EventScripts_High+41841)
    .addr .loword(EventScripts_High+41853)
    .addr .loword(EventScripts_High+41862)
    .addr .loword(EventScripts_High+41872)
    .addr .loword(EventScripts_High+41882)
    .addr .loword(EventScripts_High+41896)
    .addr .loword(EventScripts_High+41902)
    .addr .loword(EventScripts_High+41916)
    .addr .loword(EventScripts_High+41928)
    .addr .loword(EventScripts_High+41938)
    .addr .loword(EventScripts_High+41949)
    .addr .loword(EventScripts_High+41962)
    .addr .loword(EventScripts_High+41968)
    .addr .loword(EventScripts_High+41972)
    .addr .loword(EventScripts_High+41982)
    .addr .loword(EventScripts_High+41992)
    .addr .loword(EventScripts_High+42004)
    .addr .loword(EventScripts_High+42017)
    .addr .loword(EventScripts_High+42026)
    .addr .loword(EventScripts_High+42037)
    .addr .loword(EventScripts_High+42049)
    .addr .loword(EventScripts_High+42059)
    .addr .loword(EventScripts_High+42072)
    .addr .loword(EventScripts_High+42085)
    .addr .loword(EventScripts_High+42099)
    .addr .loword(EventScripts_High+42109)
    .addr .loword(EventScripts_High+42117)
    .addr .loword(EventScripts_High+42126)
    .addr .loword(EventScripts_High+42134)
    .addr .loword(EventScripts_High+42144)
    .addr .loword(EventScripts_High+42155)
    .addr .loword(EventScripts_High+42163)
    .addr .loword(EventScripts_High+42174)
    .addr .loword(EventScripts_High+42185)
    .addr .loword(EventScripts_High+42199)
    .addr .loword(EventScripts_High+42212)
    .addr .loword(EventScripts_High+42224)
    .addr .loword(EventScripts_High+42238)
    .addr .loword(EventScripts_High+42248)
    .addr .loword(EventScripts_High+42259)
    .addr .loword(EventScripts_High+42270)
    .addr .loword(EventScripts_High+42283)
    .addr .loword(EventScripts_High+42285)
    .addr .loword(EventScripts_High+42297)
    .addr .loword(EventScripts_High+42312)
    .addr .loword(EventScripts_High+42323)
    .addr .loword(EventScripts_High+42333)
    .addr .loword(EventScripts_High+42344)
    .addr .loword(EventScripts_High+42353)
    .addr .loword(EventScripts_High+42366)
    .addr .loword(EventScripts_High+42378)
    .addr .loword(EventScripts_High+42390)
    .addr .loword(EventScripts_High+42402)
    .addr .loword(EventScripts_High+42414)
    .addr .loword(EventScripts_High+42425)
    .addr .loword(EventScripts_High+42437)
    .addr .loword(EventScripts_High+42445)
    .addr .loword(EventScripts_High+42458)
    .addr .loword(EventScripts_High+42469)
    .addr .loword(EventScripts_High+42476)
    .addr .loword(EventScripts_High+42488)
    .addr .loword(EventScripts_High+42497)
    .addr .loword(EventScripts_High+42509)
    .addr .loword(EventScripts_High+42521)
    .addr .loword(EventScripts_High+42532)
    .addr .loword(EventScripts_High+42543)
    .addr .loword(EventScripts_High+42557)
    .addr .loword(EventScripts_High+42563)
    .addr .loword(EventScripts_High+42576)
    .addr .loword(EventScripts_High+42582)
    .addr .loword(EventScripts_High+42593)
    .addr .loword(EventScripts_High+42601)
    .addr .loword(EventScripts_High+42612)
    .addr .loword(EventScripts_High+42624)
    .addr .loword(EventScripts_High+42635)
    .addr .loword(EventScripts_High+42646)
    .addr .loword(EventScripts_High+42655)
    .addr .loword(EventScripts_High+42667)
    .addr .loword(EventScripts_High+42673)
    .addr .loword(EventScripts_High+42683)
    .addr .loword(EventScripts_High+42697)
    .addr .loword(EventScripts_High+42709)
    .addr .loword(EventScripts_High+42721)
    .addr .loword(EventScripts_High+42735)
    .addr .loword(EventScripts_High+42746)
    .addr .loword(EventScripts_High+42757)
    .addr .loword(EventScripts_High+42762)
    .addr .loword(EventScripts_High+42800)
    .addr .loword(EventScripts_High+42828)
    .addr .loword(EventScripts_High+42861)
    .addr .loword(EventScripts_High+42899)
    .addr .loword(EventScripts_High+42938)
    .addr .loword(EventScripts_High+42960)
    .addr .loword(EventScripts_High+42992)
    .addr .loword(EventScripts_High+43012)
    .addr .loword(EventScripts_High+43017)
    .addr .loword(EventScripts_High+43046)
    .addr .loword(EventScripts_High+43085)
    .addr .loword(EventScripts_High+43123)
    .addr .loword(EventScripts_High+43166)
    .addr .loword(EventScripts_High+43198)
    .addr .loword(EventScripts_High+43229)
    .addr .loword(EventScripts_High+43261)
    .addr .loword(EventScripts_High+43281)
    .addr .loword(EventScripts_High+43286)
    .addr .loword(EventScripts_High+43322)
    .addr .loword(EventScripts_High+43360)
    .addr .loword(EventScripts_High+43396)
    .addr .loword(EventScripts_High+43434)
    .addr .loword(EventScripts_High+43473)
    .addr .loword(EventScripts_High+43509)
    .addr .loword(EventScripts_High+43541)
    .addr .loword(EventScripts_High+43559)
    .addr .loword(EventScripts_High+43564)
    .addr .loword(EventScripts_High+43569)
    .addr .loword(EventScripts_High+43592)
    .addr .loword(EventScripts_High+43631)
    .addr .loword(EventScripts_High+43654)
    .addr .loword(EventScripts_High+43682)
    .addr .loword(EventScripts_High+43714)
    .addr .loword(EventScripts_High+43746)
    .addr .loword(EventScripts_High+43766)
    .addr .loword(EventScripts_High+43771)
    .addr .loword(EventScripts_High+43796)
    .addr .loword(EventScripts_High+43824)
    .addr .loword(EventScripts_High+43863)
    .addr .loword(EventScripts_High+43906)
    .addr .loword(EventScripts_High+43944)
    .addr .loword(EventScripts_High+43968)
    .addr .loword(EventScripts_High+44006)
    .addr .loword(EventScripts_High+44025)
    .addr .loword(EventScripts_High+44030)
    .addr .loword(EventScripts_High+44035)
    .addr .loword(EventScripts_High+44074)
    .addr .loword(EventScripts_High+44097)
    .addr .loword(EventScripts_High+44140)
    .addr .loword(EventScripts_High+44173)
    .addr .loword(EventScripts_High+44196)
    .addr .loword(EventScripts_High+44228)
    .addr .loword(EventScripts_High+44246)
    .addr .loword(EventScripts_High+44251)
    .addr .loword(EventScripts_High+44290)
    .addr .loword(EventScripts_High+44315)
    .addr .loword(EventScripts_High+44320)
    .addr .loword(EventScripts_High+44358)
    .addr .loword(EventScripts_High+44379)
    .addr .loword(EventScripts_High+44418)
    .addr .loword(EventScripts_High+44450)
    .addr .loword(EventScripts_High+44474)
    .addr .loword(EventScripts_High+44479)
    .addr .loword(EventScripts_High+44484)
    .addr .loword(EventScripts_High+44523)
    .addr .loword(EventScripts_High+44546)
    .addr .loword(EventScripts_High+44589)
    .addr .loword(EventScripts_High+44612)
    .addr .loword(EventScripts_High+44646)
    .addr .loword(EventScripts_High+44678)
    .addr .loword(EventScripts_High+44700)
    .addr .loword(EventScripts_High+44732)
    .addr .loword(EventScripts_High+44768)
    .addr .loword(EventScripts_High+44803)
    .addr .loword(EventScripts_High+44840)
    .addr .loword(EventScripts_High+44876)
    .addr .loword(EventScripts_High+44911)
    .addr .loword(EventScripts_High+44942)
    .addr .loword(EventScripts_High+44978)
    .addr .loword(EventScripts_High+45003)
    .addr .loword(EventScripts_High+45038)
    .addr .loword(EventScripts_High+45057)
    .addr .loword(EventScripts_High+45072)
    .addr .loword(EventScripts_High+45102)
    .addr .loword(EventScripts_High+45136)
    .addr .loword(EventScripts_High+45165)
    .addr .loword(EventScripts_High+45199)
    .addr .loword(EventScripts_High+45235)
    .addr .loword(EventScripts_High+45273)
    .addr .loword(EventScripts_High+45306)
    .addr .loword(EventScripts_High+45344)
    .addr .loword(EventScripts_High+45368)
    .addr .loword(EventScripts_High+45402)
    .addr .loword(EventScripts_High+45436)
    .addr .loword(EventScripts_High+45472)
    .addr .loword(EventScripts_High+45508)
    .addr .loword(EventScripts_High+45528)
    .addr .loword(EventScripts_High+45565)
    .addr .loword(EventScripts_High+45602)
    .addr .loword(EventScripts_High+45625)
    .addr .loword(EventScripts_High+45650)
    .addr .loword(EventScripts_High+45676)
    .addr .loword(EventScripts_High+45709)
    .addr .loword(EventScripts_High+45718)
    .addr .loword(EventScripts_High+45746)
    .addr .loword(EventScripts_High+45783)
    .addr .loword(EventScripts_High+45792)
    .addr .loword(EventScripts_High+45829)
    .addr .loword(EventScripts_High+45856)
    .addr .loword(EventScripts_High+45895)
    .addr .loword(EventScripts_High+45930)
    .addr .loword(EventScripts_High+45962)
    .addr .loword(EventScripts_High+45996)
    .addr .loword(EventScripts_High+46010)
    .addr .loword(EventScripts_High+46017)
    .addr .loword(EventScripts_High+46030)
    .addr .loword(EventScripts_High+46038)
    .addr .loword(EventScripts_High+46052)
    .addr .loword(EventScripts_High+46066)
    .addr .loword(EventScripts_High+46081)
    .addr .loword(EventScripts_High+46096)
    .addr .loword(EventScripts_High+46111)
    .addr .loword(EventScripts_High+46126)
    .addr .loword(EventScripts_High+46141)
    .addr .loword(EventScripts_High+46153)
    .addr .loword(EventScripts_High+46161)
    .addr .loword(EventScripts_High+46174)
    .addr .loword(EventScripts_High+46183)
    .addr .loword(EventScripts_High+46191)
    .addr .loword(EventScripts_High+46201)
    .addr .loword(EventScripts_High+46211)
    .addr .loword(EventScripts_High+46221)
    .addr .loword(EventScripts_High+46233)
    .addr .loword(EventScripts_High+46241)
    .addr .loword(EventScripts_High+46255)
    .addr .loword(EventScripts_High+46267)
    .addr .loword(EventScripts_High+46275)
    .addr .loword(EventScripts_High+46287)
    .addr .loword(EventScripts_High+46302)
    .addr .loword(EventScripts_High+46312)
    .addr .loword(EventScripts_High+46326)
    .addr .loword(EventScripts_High+46340)
    .addr .loword(EventScripts_High+46354)
    .addr .loword(EventScripts_High+46367)
    .addr .loword(EventScripts_High+46368)
    .addr .loword(EventScripts_High+46369)
    .addr .loword(EventScripts_High+46370)
    .addr .loword(EventScripts_High+46371)
    .addr .loword(EventScripts_High+46372)
    .addr .loword(EventScripts_High+46373)
    .addr .loword(EventScripts_High+46374)
    .addr .loword(EventScripts_High+46375)
    .addr .loword(EventScripts_High+46376)
    .addr .loword(EventScripts_High+46377)
    .addr .loword(EventScripts_High+46378)
    .addr .loword(EventScripts_High+46379)
    .addr .loword(EventScripts_High+46380)
    .addr .loword(EventScripts_High+46381)
    .addr .loword(EventScripts_High+46382)
    .addr .loword(EventScripts_High+46383)
    .addr .loword(EventScripts_High+46384)
    .addr .loword(EventScripts_High+46385)
    .addr .loword(EventScripts_High+46386)
    .addr .loword(EventScripts_High+46387)
    .addr .loword(EventScripts_High+46388)
    .addr .loword(EventScripts_High+46389)
    .addr .loword(EventScripts_High+46390)
    .addr .loword(EventScripts_High+46391)
    .addr .loword(EventScripts_High+46392)
    .addr .loword(EventScripts_High+46393)
    .addr .loword(EventScripts_High+46394)
    .addr .loword(EventScripts_High+46395)
    .addr .loword(EventScripts_High+46396)
    .addr .loword(EventScripts_High+46397)
    .addr .loword(EventScripts_High+46398)
    .addr .loword(EventScripts_High+46426)
    .incbin "assets/event/event_ca.bin", $C02, $A97A
    .incbin "rom/CAB57C.bin", $0, $3

data_CAB57F:
    .incbin "rom/CAB57C.bin", $3, $39

data_CAB5B8:
    .incbin "rom/CAB57C.bin", $3C, $D

data_CAB5C5:
    .incbin "rom/CAB57C.bin", $49, $8

data_CAB5CD:
    .incbin "rom/CAB57C.bin", $51, $47

data_CAB614:
    .incbin "rom/CAB57C.bin", $98, $3A

data_CAB64E:
    .incbin "rom/CAB57C.bin", $D2, $3

data_CAB651:
    .incbin "rom/CAB57C.bin", $D5, $11

data_CAB662:
    .incbin "rom/CAB57C.bin", $E6, $2E

data_CAB690:
    .incbin "rom/CAB57C.bin", $114, $A0

data_CAB730:
    .incbin "rom/CAB57C.bin", $1B4, $36

data_CAB766:
    .incbin "rom/CAB57C.bin", $1EA, $D8

data_CAB83E:
    .incbin "rom/CAB57C.bin", $2C2, $5F

data_CAB89D:
    .incbin "rom/CAB57C.bin", $321, $A3

data_CAB940:
    .incbin "rom/CAB57C.bin", $3C4, $48

data_CAB988:
    .incbin "rom/CAB57C.bin", $40C, $74

data_CAB9FC:
    .incbin "rom/CAB57C.bin", $480, $17

data_CABA13:
    .incbin "rom/CAB57C.bin", $497, $20

data_CABA33:
    .incbin "rom/CAB57C.bin", $4B7, $84

data_CABAB7:
    .incbin "rom/CAB57C.bin", $53B, $1E

data_CABAD5:
    .incbin "rom/CAB57C.bin", $559, $38

data_CABB0D:
    .incbin "rom/CAB57C.bin", $591, $13

data_CABB20:
    .incbin "rom/CAB57C.bin", $5A4, $1C

data_CABB3C:
    .incbin "rom/CAB57C.bin", $5C0, $33

data_CABB6F:
    .incbin "rom/CAB57C.bin", $5F3, $40

data_CABBAF:
    .incbin "rom/CAB57C.bin", $633, $8B

data_CABC3A:
    .incbin "rom/CAB57C.bin", $6BE, $23

data_CABC5D:
    .incbin "rom/CAB57C.bin", $6E1, $25

data_CABC82:
    .incbin "rom/CAB57C.bin", $706, $5B

data_CABCDD:
    .incbin "rom/CAB57C.bin", $761, $48

data_CABD25:
    .incbin "rom/CAB57C.bin", $7A9, $72

data_CABD97:
    .incbin "rom/CAB57C.bin", $81B, $8

data_CABD9F:
    .incbin "rom/CAB57C.bin", $823, $7

data_CABDA6:
    .incbin "rom/CAB57C.bin", $82A, $D

data_CABDB3:
    .incbin "rom/CAB57C.bin", $837, $D

data_CABDC0:
    .incbin "rom/CAB57C.bin", $844, $F

data_CABDCF:
    .incbin "rom/CAB57C.bin", $853, $1F

data_CABDEE:
    .incbin "rom/CAB57C.bin", $872, $E

data_CABDFC:
    .incbin "rom/CAB57C.bin", $880, $1

data_CABDFD:
    .incbin "rom/CAB57C.bin", $881, $3

Setup_PaletteLists:
    .incbin "assets/vm/setup_palettes.bin"
    .incbin "rom/CABE58.bin", $0, $18

data_CABE70:
    .incbin "rom/CABE58.bin", $18, $2A

data_CABE9A:
    .incbin "rom/CABE58.bin", $42, $1B

data_CABEB5:
    .incbin "rom/CABE58.bin", $5D, $5

data_CABEBA:
    .incbin "rom/CABE58.bin", $62, $56

data_CABF10:
    .incbin "rom/CABE58.bin", $B8, $74

data_CABF84:
    .incbin "rom/CABE58.bin", $12C, $1

data_CABF85:
    .incbin "rom/CABE58.bin", $12D, $6

data_CABF8B:
    .incbin "rom/CABE58.bin", $133, $4

data_CABF8F:
    .incbin "rom/CABE58.bin", $137, $3

data_CABF92:
    .incbin "rom/CABE58.bin", $13A, $2

data_CABF94:
    .incbin "rom/CABE58.bin", $13C, $5

data_CABF99:
    .incbin "rom/CABE58.bin", $141, $5

data_CABF9E:
    .incbin "rom/CABE58.bin", $146, $20

data_CABFBE:
    .incbin "rom/CABE58.bin", $166, $1

data_CABFBF:
    .incbin "rom/CABE58.bin", $167, $43

data_CAC002:
    .incbin "rom/CABE58.bin", $1AA, $27

data_CAC029:
    .incbin "rom/CABE58.bin", $1D1, $58

data_CAC081:
    .incbin "rom/CABE58.bin", $229, $3

data_CAC084:
    .incbin "rom/CABE58.bin", $22C, $1

data_CAC085:
    .incbin "rom/CABE58.bin", $22D, $F

data_CAC094:
    .incbin "rom/CABE58.bin", $23C, $BE

data_CAC152:
    .incbin "rom/CABE58.bin", $2FA, $58

data_CAC1AA:
    .incbin "rom/CABE58.bin", $352, $33

data_CAC1DD:
    .incbin "rom/CABE58.bin", $385, $A7

data_CAC284:
    .incbin "rom/CABE58.bin", $42C, $1

data_CAC285:
    .incbin "rom/CABE58.bin", $42D, $E

data_CAC293:
    .incbin "rom/CABE58.bin", $43B, $1

data_CAC294:
    .incbin "rom/CABE58.bin", $43C, $F

data_CAC2A3:
    .incbin "rom/CABE58.bin", $44B, $5

data_CAC2A8:
    .incbin "rom/CABE58.bin", $450, $8E

data_CAC336:
    .incbin "rom/CABE58.bin", $4DE, $2C

data_CAC362:
    .incbin "rom/CABE58.bin", $50A, $2D

data_CAC38F:
    .incbin "rom/CABE58.bin", $537, $28

data_CAC3B7:
    .incbin "rom/CABE58.bin", $55F, $4E

data_CAC405:
    .incbin "rom/CABE58.bin", $5AD, $2D

data_CAC432:
    .incbin "rom/CABE58.bin", $5DA, $9E

data_CAC4D0:
    .incbin "rom/CABE58.bin", $678, $2A

data_CAC4FA:
    .incbin "rom/CABE58.bin", $6A2, $7

data_CAC501:
    .incbin "rom/CABE58.bin", $6A9, $2F

data_CAC530:
    .incbin "rom/CABE58.bin", $6D8, $14

data_CAC544:
    .incbin "rom/CABE58.bin", $6EC, $22

data_CAC566:
    .incbin "rom/CABE58.bin", $70E, $20

data_CAC586:
    .incbin "rom/CABE58.bin", $72E, $6

data_CAC58C:
    .incbin "rom/CABE58.bin", $734, $3

data_CAC58F:
    .incbin "rom/CABE58.bin", $737, $C

data_CAC59B:
    .incbin "rom/CABE58.bin", $743, $7

data_CAC5A2:
    .incbin "rom/CABE58.bin", $74A, $3

data_CAC5A5:
    .incbin "rom/CABE58.bin", $74D, $7

data_CAC5AC:
    .incbin "rom/CABE58.bin", $754, $30

data_CAC5DC:
    .incbin "rom/CABE58.bin", $784, $22

data_CAC5FE:
    .incbin "rom/CABE58.bin", $7A6, $2B

data_CAC629:
    .incbin "rom/CABE58.bin", $7D1, $19

data_CAC642:
    .incbin "rom/CABE58.bin", $7EA, $20

data_CAC662:
    .incbin "rom/CABE58.bin", $80A, $22

data_CAC684:
    .incbin "rom/CABE58.bin", $82C, $1

data_CAC685:
    .incbin "rom/CABE58.bin", $82D, $25

data_CAC6AA:
    .incbin "rom/CABE58.bin", $852, $23

data_CAC6CD:
    .incbin "rom/CABE58.bin", $875, $98

data_CAC765:
    .incbin "rom/CABE58.bin", $90D, $29

data_CAC78E:
    .incbin "rom/CABE58.bin", $936, $22

data_CAC7B0:
    .incbin "rom/CABE58.bin", $958, $26

data_CAC7D6:
    .incbin "rom/CABE58.bin", $97E, $2B

data_CAC801:
    .incbin "rom/CABE58.bin", $9A9, $1

data_CAC802:
    .incbin "rom/CABE58.bin", $9AA, $2D

data_CAC82F:
    .incbin "rom/CABE58.bin", $9D7, $36

data_CAC865:
    .incbin "rom/CABE58.bin", $A0D, $1C

data_CAC881:
    .incbin "rom/CABE58.bin", $A29, $3

data_CAC884:
    .incbin "rom/CABE58.bin", $A2C, $1

data_CAC885:
    .incbin "rom/CABE58.bin", $A2D, $1

data_CAC886:
    .incbin "rom/CABE58.bin", $A2E, $2

data_CAC888:
    .incbin "rom/CABE58.bin", $A30, $2

data_CAC88A:
    .incbin "rom/CABE58.bin", $A32, $2

data_CAC88C:
    .incbin "rom/CABE58.bin", $A34, $1

data_CAC88D:
    .incbin "rom/CABE58.bin", $A35, $6

data_CAC893:
    .incbin "rom/CABE58.bin", $A3B, $1

data_CAC894:
    .incbin "rom/CABE58.bin", $A3C, $5

data_CAC899:
    .incbin "rom/CABE58.bin", $A41, $8

data_CAC8A1:
    .incbin "rom/CABE58.bin", $A49, $A

data_CAC8AB:
    .incbin "rom/CABE58.bin", $A53, $3

data_CAC8AE:
    .incbin "rom/CABE58.bin", $A56, $8

data_CAC8B6:
    .incbin "rom/CABE58.bin", $A5E, $2D

data_CAC8E3:
    .incbin "rom/CABE58.bin", $A8B, $1E

data_CAC901:
    .incbin "rom/CABE58.bin", $AA9, $50

data_CAC951:
    .incbin "rom/CABE58.bin", $AF9, $28

data_CAC979:
    .incbin "rom/CABE58.bin", $B21, $12

data_CAC98B:
    .incbin "rom/CABE58.bin", $B33, $49

data_CAC9D4:
    .incbin "rom/CABE58.bin", $B7C, $2E

data_CACA02:
    .incbin "rom/CABE58.bin", $BAA, $83

data_CACA85:
    .incbin "rom/CABE58.bin", $C2D, $3

data_CACA88:
    .incbin "rom/CABE58.bin", $C30, $7

data_CACA8F:
    .incbin "rom/CABE58.bin", $C37, $4

data_CACA93:
    .incbin "rom/CABE58.bin", $C3B, $1

data_CACA94:
    .incbin "rom/CABE58.bin", $C3C, $3

data_CACA97:
    .incbin "rom/CABE58.bin", $C3F, $2

data_CACA99:
    .incbin "rom/CABE58.bin", $C41, $2

data_CACA9B:
    .incbin "rom/CABE58.bin", $C43, $8

data_CACAA3:
    .incbin "rom/CABE58.bin", $C4B, $25

data_CACAC8:
    .incbin "rom/CABE58.bin", $C70, $3B

data_CACB03:
    .incbin "rom/CABE58.bin", $CAB, $40

data_CACB43:
    .incbin "rom/CABE58.bin", $CEB, $3D

data_CACB80:
    .incbin "rom/CABE58.bin", $D28, $16

data_CACB96:
    .incbin "rom/CABE58.bin", $D3E, $7F

data_CACC15:
    .incbin "rom/CABE58.bin", $DBD, $1

data_CACC16:
    .incbin "rom/CABE58.bin", $DBE, $15

data_CACC2B:
    .incbin "rom/CABE58.bin", $DD3, $6

data_CACC31:
    .incbin "rom/CABE58.bin", $DD9, $6

data_CACC37:
    .incbin "rom/CABE58.bin", $DDF, $6

data_CACC3D:
    .incbin "rom/CABE58.bin", $DE5, $6

data_CACC43:
    .incbin "rom/CABE58.bin", $DEB, $6

data_CACC49:
    .incbin "rom/CABE58.bin", $DF1, $6

data_CACC4F:
    .incbin "rom/CABE58.bin", $DF7, $6

data_CACC55:
    .incbin "rom/CABE58.bin", $DFD, $6

data_CACC5B:
    .incbin "rom/CABE58.bin", $E03, $6

data_CACC61:
    .incbin "rom/CABE58.bin", $E09, $6

data_CACC67:
    .incbin "rom/CABE58.bin", $E0F, $6

data_CACC6D:
    .incbin "rom/CABE58.bin", $E15, $6

data_CACC73:
    .incbin "rom/CABE58.bin", $E1B, $6

data_CACC79:
    .incbin "rom/CABE58.bin", $E21, $6

data_CACC7F:
    .incbin "rom/CABE58.bin", $E27, $1

data_CACC80:
    .incbin "rom/CABE58.bin", $E28, $5

data_CACC85:
    .incbin "rom/CABE58.bin", $E2D, $2E

data_CACCB3:
    .incbin "rom/CABE58.bin", $E5B, $1A

data_CACCCD:
    .incbin "rom/CABE58.bin", $E75, $53

data_CACD20:
    .incbin "rom/CABE58.bin", $EC8, $4

data_CACD24:
    .incbin "rom/CABE58.bin", $ECC, $2A

data_CACD4E:
    .incbin "rom/CABE58.bin", $EF6, $8

data_CACD56:
    .incbin "rom/CABE58.bin", $EFE, $1

data_CACD57:
    .incbin "rom/CABE58.bin", $EFF, $1

data_CACD58:
    .incbin "rom/CABE58.bin", $F00, $79

data_CACDD1:
    .incbin "rom/CABE58.bin", $F79, $3C

data_CACE0D:
    .incbin "rom/CABE58.bin", $FB5, $25

data_CACE32:
    .incbin "rom/CABE58.bin", $FDA, $1

data_CACE33:
    .incbin "rom/CABE58.bin", $FDB, $1

data_CACE34:
    .incbin "rom/CABE58.bin", $FDC, $1

data_CACE35:
    .incbin "rom/CABE58.bin", $FDD, $1

data_CACE36:
    .incbin "rom/CABE58.bin", $FDE, $1

data_CACE37:
    .incbin "rom/CABE58.bin", $FDF, $1

data_CACE38:
    .incbin "rom/CABE58.bin", $FE0, $9

data_CACE41:
    .incbin "rom/CABE58.bin", $FE9, $A

data_CACE4B:
    .incbin "rom/CABE58.bin", $FF3, $A

data_CACE55:
    .incbin "rom/CABE58.bin", $FFD, $A

data_CACE5F:
    .incbin "rom/CABE58.bin", $1007, $A

data_CACE69:
    .incbin "rom/CABE58.bin", $1011, $B

data_CACE74:
    .incbin "rom/CABE58.bin", $101C, $B

data_CACE7F:
    .incbin "rom/CABE58.bin", $1027, $B

data_CACE8A:
    .incbin "rom/CABE58.bin", $1032, $B

data_CACE95:
    .incbin "rom/CABE58.bin", $103D, $1

data_CACE96:
    .incbin "rom/CABE58.bin", $103E, $1

data_CACE97:
    .incbin "rom/CABE58.bin", $103F, $1

data_CACE98:
    .incbin "rom/CABE58.bin", $1040, $1

data_CACE99:
    .incbin "rom/CABE58.bin", $1041, $1

data_CACE9A:
    .incbin "rom/CABE58.bin", $1042, $1

data_CACE9B:
    .incbin "rom/CABE58.bin", $1043, $1

data_CACE9C:
    .incbin "rom/CABE58.bin", $1044, $17

data_CACEB3:
    .incbin "rom/CABE58.bin", $105B, $2D

data_CACEE0:
    .incbin "rom/CABE58.bin", $1088, $50

data_CACF30:
    .incbin "rom/CABE58.bin", $10D8, $5

data_CACF35:
    .incbin "rom/CABE58.bin", $10DD, $8

data_CACF3D:
    .incbin "rom/CABE58.bin", $10E5, $8

data_CACF45:
    .incbin "rom/CABE58.bin", $10ED, $8

data_CACF4D:
    .incbin "rom/CABE58.bin", $10F5, $18

data_CACF65:
    .incbin "rom/CABE58.bin", $110D, $5

data_CACF6A:
    .incbin "rom/CABE58.bin", $1112, $5

data_CACF6F:
    .incbin "rom/CABE58.bin", $1117, $5

data_CACF74:
    .incbin "rom/CABE58.bin", $111C, $5

data_CACF79:
    .incbin "rom/CABE58.bin", $1121, $5

data_CACF7E:
    .incbin "rom/CABE58.bin", $1126, $5

data_CACF83:
    .incbin "rom/CABE58.bin", $112B, $5

data_CACF88:
    .incbin "rom/CABE58.bin", $1130, $5

data_CACF8D:
    .incbin "rom/CABE58.bin", $1135, $5

data_CACF92:
    .incbin "rom/CABE58.bin", $113A, $5

data_CACF97:
    .incbin "rom/CABE58.bin", $113F, $5

data_CACF9C:
    .incbin "rom/CABE58.bin", $1144, $5

data_CACFA1:
    .incbin "rom/CABE58.bin", $1149, $5

data_CACFA6:
    .incbin "rom/CABE58.bin", $114E, $5

data_CACFAB:
    .incbin "rom/CABE58.bin", $1153, $5

data_CACFB0:
    .incbin "rom/CABE58.bin", $1158, $5

data_CACFB5:
    .incbin "rom/CABE58.bin", $115D, $5

data_CACFBA:
    .incbin "rom/CABE58.bin", $1162, $1

data_CACFBB:
    .incbin "rom/CABE58.bin", $1163, $1

data_CACFBC:
    .incbin "rom/CABE58.bin", $1164, $1

data_CACFBD:
    .incbin "rom/CABE58.bin", $1165, $1

data_CACFBE:
    .incbin "rom/CABE58.bin", $1166, $1

data_CACFBF:
    .incbin "rom/CABE58.bin", $1167, $1

data_CACFC0:
    .incbin "rom/CABE58.bin", $1168, $1

data_CACFC1:
    .incbin "rom/CABE58.bin", $1169, $28

data_CACFE9:
    .incbin "rom/CABE58.bin", $1191, $30

data_CAD019:
    .incbin "rom/CABE58.bin", $11C1, $30

data_CAD049:
    .incbin "rom/CABE58.bin", $11F1, $30

data_CAD079:
    .incbin "rom/CABE58.bin", $1221, $20

data_CAD099:
    .incbin "rom/CABE58.bin", $1241, $30

data_CAD0C9:
    .incbin "rom/CABE58.bin", $1271, $30

data_CAD0F9:
    .incbin "rom/CABE58.bin", $12A1, $28

data_CAD121:
    .incbin "rom/CABE58.bin", $12C9, $13

data_CAD134:
    .incbin "rom/CABE58.bin", $12DC, $14

data_CAD148:
    .incbin "rom/CABE58.bin", $12F0, $15

data_CAD15D:
    .incbin "rom/CABE58.bin", $1305, $17

data_CAD174:
    .incbin "rom/CABE58.bin", $131C, $14

data_CAD188:
    .incbin "rom/CABE58.bin", $1330, $13

data_CAD19B:
    .incbin "rom/CABE58.bin", $1343, $12

data_CAD1AD:
    .incbin "rom/CABE58.bin", $1355, $13

data_CAD1C0:
    .incbin "rom/CABE58.bin", $1368, $18

data_CAD1D8:
    .incbin "rom/CABE58.bin", $1380, $1

data_CAD1D9:
    .incbin "rom/CABE58.bin", $1381, $1

data_CAD1DA:
    .incbin "rom/CABE58.bin", $1382, $5E

data_CAD238:
    .incbin "rom/CABE58.bin", $13E0, $35

data_CAD26D:
    .incbin "rom/CABE58.bin", $1415, $A9

data_CAD316:
    .incbin "rom/CABE58.bin", $14BE, $30

data_CAD346:
    .incbin "rom/CABE58.bin", $14EE, $3D

data_CAD383:
    .incbin "rom/CABE58.bin", $152B, $A

data_CAD38D:
    .incbin "rom/CABE58.bin", $1535, $6

data_CAD393:
    .incbin "rom/CABE58.bin", $153B, $90

data_CAD423:
    .incbin "rom/CABE58.bin", $15CB, $8

data_CAD42B:
    .incbin "rom/CABE58.bin", $15D3, $8

data_CAD433:
    .incbin "rom/CABE58.bin", $15DB, $D4

data_CAD507:
    .incbin "rom/CABE58.bin", $16AF, $6

data_CAD50D:
    .incbin "rom/CABE58.bin", $16B5, $1A7

data_CAD6B4:
    .incbin "rom/CABE58.bin", $185C, $19

data_CAD6CD:
    .incbin "rom/CABE58.bin", $1875, $2F

data_CAD6FC:
    .incbin "rom/CABE58.bin", $18A4, $10

data_CAD70C:
    .incbin "rom/CABE58.bin", $18B4, $32

data_CAD73E:
    .incbin "rom/CABE58.bin", $18E6, $23

data_CAD761:
    .incbin "rom/CABE58.bin", $1909, $39

data_CAD79A:
    .incbin "rom/CABE58.bin", $1942, $30

data_CAD7CA:
    .incbin "rom/CABE58.bin", $1972, $1

data_CAD7CB:
    .incbin "rom/CABE58.bin", $1973, $4A

data_CAD815:
    .incbin "rom/CABE58.bin", $19BD, $1

data_CAD816:
    .incbin "rom/CABE58.bin", $19BE, $1

data_CAD817:
    .incbin "rom/CABE58.bin", $19BF, $1

data_CAD818:
    .incbin "rom/CABE58.bin", $19C0, $83

data_CAD89B:
    .incbin "rom/CABE58.bin", $1A43, $1A

data_CAD8B5:
    .incbin "rom/CABE58.bin", $1A5D, $2E

data_CAD8E3:
    .incbin "rom/CABE58.bin", $1A8B, $5

data_CAD8E8:
    .incbin "rom/CABE58.bin", $1A90, $F

data_CAD8F7:
    .incbin "rom/CABE58.bin", $1A9F, $A

data_CAD901:
    .incbin "rom/CABE58.bin", $1AA9, $A

data_CAD90B:
    .incbin "rom/CABE58.bin", $1AB3, $5

data_CAD910:
    .incbin "rom/CABE58.bin", $1AB8, $7E

data_CAD98E:
    .incbin "rom/CABE58.bin", $1B36, $1B

data_CAD9A9:
    .incbin "rom/CABE58.bin", $1B51, $24

data_CAD9CD:
    .incbin "rom/CABE58.bin", $1B75, $49

data_CADA16:
    .incbin "rom/CABE58.bin", $1BBE, $1D

data_CADA33:
    .incbin "rom/CABE58.bin", $1BDB, $31

data_CADA64:
    .incbin "rom/CABE58.bin", $1C0C, $1

data_CADA65:
    .incbin "rom/CABE58.bin", $1C0D, $5

data_CADA6A:
    .incbin "rom/CABE58.bin", $1C12, $61

data_CADACB:
    .incbin "rom/CABE58.bin", $1C73, $164

data_CADC2F:
    .incbin "rom/CABE58.bin", $1DD7, $33

data_CADC62:
    .incbin "rom/CABE58.bin", $1E0A, $17

data_CADC79:
    .incbin "rom/CABE58.bin", $1E21, $1B

data_CADC94:
    .incbin "rom/CABE58.bin", $1E3C, $26

data_CADCBA:
    .incbin "rom/CABE58.bin", $1E62, $1E

data_CADCD8:
    .incbin "rom/CABE58.bin", $1E80, $25

data_CADCFD:
    .incbin "rom/CABE58.bin", $1EA5, $1

data_CADCFE:
    .incbin "rom/CABE58.bin", $1EA6, $1

data_CADCFF:
    .incbin "rom/CABE58.bin", $1EA7, $13

data_CADD12:
    .incbin "rom/CABE58.bin", $1EBA, $FC

data_CADE0E:
    .incbin "rom/CABE58.bin", $1FB6, $9

data_CADE17:
    .incbin "rom/CABE58.bin", $1FBF, $131

data_CADF48:
    .incbin "rom/CABE58.bin", $20F0, $1E

data_CADF66:
    .incbin "rom/CABE58.bin", $210E, $28

data_CADF8E:
    .incbin "rom/CABE58.bin", $2136, $34

data_CADFC2:
    .incbin "rom/CABE58.bin", $216A, $1

data_CADFC3:
    .incbin "rom/CABE58.bin", $216B, $2E

data_CADFF1:
    .incbin "rom/CABE58.bin", $2199, $8B

data_CAE07C:
    .incbin "rom/CABE58.bin", $2224, $1

data_CAE07D:
    .incbin "rom/CABE58.bin", $2225, $11

data_CAE08E:
    .incbin "rom/CABE58.bin", $2236, $D

data_CAE09B:
    .incbin "rom/CABE58.bin", $2243, $8

data_CAE0A3:
    .incbin "rom/CABE58.bin", $224B, $35

data_CAE0D8:
    .incbin "rom/CABE58.bin", $2280, $21

data_CAE0F9:
    .incbin "rom/CABE58.bin", $22A1, $B

data_CAE104:
    .incbin "rom/CABE58.bin", $22AC, $10

data_CAE114:
    .incbin "rom/CABE58.bin", $22BC, $D

data_CAE121:
    .incbin "rom/CABE58.bin", $22C9, $8

data_CAE129:
    .incbin "rom/CABE58.bin", $22D1, $8

data_CAE131:
    .incbin "rom/CABE58.bin", $22D9, $1CF

data_CAE300:
    .incbin "rom/CABE58.bin", $24A8, $2B

data_CAE32B:
    .incbin "rom/CABE58.bin", $24D3, $1

data_CAE32C:
    .incbin "rom/CABE58.bin", $24D4, $20

data_CAE34C:
    .incbin "rom/CABE58.bin", $24F4, $42

data_CAE38E:
    .incbin "rom/CABE58.bin", $2536, $2C

data_CAE3BA:
    .incbin "rom/CABE58.bin", $2562, $4B

data_CAE405:
    .incbin "rom/CABE58.bin", $25AD, $11

data_CAE416:
    .incbin "rom/CABE58.bin", $25BE, $39

data_CAE44F:
    .incbin "rom/CABE58.bin", $25F7, $B

data_CAE45A:
    .incbin "rom/CABE58.bin", $2602, $2C

data_CAE486:
    .incbin "rom/CABE58.bin", $262E, $2A

data_CAE4B0:
    .incbin "rom/CABE58.bin", $2658, $34

data_CAE4E4:
    .incbin "rom/CABE58.bin", $268C, $1A

data_CAE4FE:
    .incbin "rom/CABE58.bin", $26A6, $1A

data_CAE518:
    .incbin "rom/CABE58.bin", $26C0, $2F

data_CAE547:
    .incbin "rom/CABE58.bin", $26EF, $35

data_CAE57C:
    .incbin "rom/CABE58.bin", $2724, $42

data_CAE5BE:
    .incbin "rom/CABE58.bin", $2766, $1E

data_CAE5DC:
    .incbin "rom/CABE58.bin", $2784, $1D

data_CAE5F9:
    .incbin "rom/CABE58.bin", $27A1, $64

data_CAE65D:
    .incbin "rom/CABE58.bin", $2805, $1

data_CAE65E:
    .incbin "rom/CABE58.bin", $2806, $1

data_CAE65F:
    .incbin "rom/CABE58.bin", $2807, $19

data_CAE678:
    .incbin "rom/CABE58.bin", $2820, $38

data_CAE6B0:
    .incbin "rom/CABE58.bin", $2858, $16

data_CAE6C6:
    .incbin "rom/CABE58.bin", $286E, $1F

data_CAE6E5:
    .incbin "rom/CABE58.bin", $288D, $86

data_CAE76B:
    .incbin "rom/CABE58.bin", $2913, $2F

data_CAE79A:
    .incbin "rom/CABE58.bin", $2942, $24

data_CAE7BE:
    .incbin "rom/CABE58.bin", $2966, $15

data_CAE7D3:
    .incbin "rom/CABE58.bin", $297B, $71

data_CAE844:
    .incbin "rom/CABE58.bin", $29EC, $31

data_CAE875:
    .incbin "rom/CABE58.bin", $2A1D, $19

data_CAE88E:
    .incbin "rom/CABE58.bin", $2A36, $2E

data_CAE8BC:
    .incbin "rom/CABE58.bin", $2A64, $2C

data_CAE8E8:
    .incbin "rom/CABE58.bin", $2A90, $29

data_CAE911:
    .incbin "rom/CABE58.bin", $2AB9, $81

data_CAE992:
    .incbin "rom/CABE58.bin", $2B3A, $E

data_CAE9A0:
    .incbin "rom/CABE58.bin", $2B48, $70

data_CAEA10:
    .incbin "rom/CABE58.bin", $2BB8, $40

data_CAEA50:
    .incbin "rom/CABE58.bin", $2BF8, $34

data_CAEA84:
    .incbin "rom/CABE58.bin", $2C2C, $32

data_CAEAB6:
    .incbin "rom/CABE58.bin", $2C5E, $78

data_CAEB2E:
    .incbin "rom/CABE58.bin", $2CD6, $43

data_CAEB71:
    .incbin "rom/CABE58.bin", $2D19, $31

data_CAEBA2:
    .incbin "rom/CABE58.bin", $2D4A, $1A

data_CAEBBC:
    .incbin "rom/CABE58.bin", $2D64, $30

data_CAEBEC:
    .incbin "rom/CABE58.bin", $2D94, $2C

data_CAEC18:
    .incbin "rom/CABE58.bin", $2DC0, $2D

data_CAEC45:
    .incbin "rom/CABE58.bin", $2DED, $43

data_CAEC88:
    .incbin "rom/CABE58.bin", $2E30, $C4

data_CAED4C:
    .incbin "rom/CABE58.bin", $2EF4, $7F

data_CAEDCB:
    .incbin "rom/CABE58.bin", $2F73, $33

data_CAEDFE:
    .incbin "rom/CABE58.bin", $2FA6, $3

data_CAEE01:
    .incbin "rom/CABE58.bin", $2FA9, $3

data_CAEE04:
    .incbin "rom/CABE58.bin", $2FAC, $3

data_CAEE07:
    .incbin "rom/CABE58.bin", $2FAF, $28

data_CAEE2F:
    .incbin "rom/CABE58.bin", $2FD7, $14

data_CAEE43:
    .incbin "rom/CABE58.bin", $2FEB, $9C

data_CAEEDF:
    .incbin "rom/CABE58.bin", $3087, $2F

data_CAEF0E:
    .incbin "rom/CABE58.bin", $30B6, $52

data_CAEF60:
    .incbin "rom/CABE58.bin", $3108, $24

data_CAEF84:
    .incbin "rom/CABE58.bin", $312C, $24

data_CAEFA8:
    .incbin "rom/CABE58.bin", $3150, $9F

data_CAF047:
    .incbin "rom/CABE58.bin", $31EF, $5E

data_CAF0A5:
    .incbin "rom/CABE58.bin", $324D, $33

data_CAF0D8:
    .incbin "rom/CABE58.bin", $3280, $1F

data_CAF0F7:
    .incbin "rom/CABE58.bin", $329F, $A4

data_CAF19B:
    .incbin "rom/CABE58.bin", $3343, $5B

data_CAF1F6:
    .incbin "rom/CABE58.bin", $339E, $9D

data_CAF293:
    .incbin "rom/CABE58.bin", $343B, $33

data_CAF2C6:
    .incbin "rom/CABE58.bin", $346E, $1

data_CAF2C7:
    .incbin "rom/CABE58.bin", $346F, $1

data_CAF2C8:
    .incbin "rom/CABE58.bin", $3470, $1

data_CAF2C9:
    .incbin "rom/CABE58.bin", $3471, $1

data_CAF2CA:
    .incbin "rom/CABE58.bin", $3472, $1

data_CAF2CB:
    .incbin "rom/CABE58.bin", $3473, $1

data_CAF2CC:
    .incbin "rom/CABE58.bin", $3474, $1

data_CAF2CD:
    .incbin "rom/CABE58.bin", $3475, $1

data_CAF2CE:
    .incbin "rom/CABE58.bin", $3476, $1

data_CAF2CF:
    .incbin "rom/CABE58.bin", $3477, $1

data_CAF2D0:
    .incbin "rom/CABE58.bin", $3478, $1

data_CAF2D1:
    .incbin "rom/CABE58.bin", $3479, $1

data_CAF2D2:
    .incbin "rom/CABE58.bin", $347A, $1

data_CAF2D3:
    .incbin "rom/CABE58.bin", $347B, $1

data_CAF2D4:
    .incbin "rom/CABE58.bin", $347C, $90F

data_CAFBE3:
    .incbin "rom/CABE58.bin", $3D8B, $24D

data_CAFE30:
    .incbin "rom/CABE58.bin", $3FD8, $DF

data_CAFF0F:
    .incbin "rom/CABE58.bin", $40B7, $6

data_CAFF15:
    .incbin "rom/CABE58.bin", $40BD, $14

data_CAFF29:
    .incbin "rom/CABE58.bin", $40D1, $1

data_CAFF2A:
    .incbin "rom/CABE58.bin", $40D2, $46
    .res 143, $FF

data_CAFFFF:
    .res 1, $FF
