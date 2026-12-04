/proc/GameUIPromptPageHTML()
	return {"<!DOCTYPE html><html><head><meta charset='utf-8'><title>p201prompt</title><style>
html,body{margin:0;padding:0;background:transparent;overflow:hidden;width:100%;height:100%}
body{user-select:none;-webkit-user-select:none;font-kerning:none;font-variant-ligatures:none;cursor:default}
#root{position:absolute;left:0;top:0;transform-origin:0 0}
#veil{position:absolute;left:0;top:0;display:none;background:rgba(8,14,30,0.7216)}
#stage{position:absolute;left:0;top:0;outline:0}
.a{position:absolute;left:0;top:0}
.grp{will-change:transform,opacity}
.nine{box-sizing:border-box;border-style:solid;border-color:transparent}
.t{position:absolute;white-space:pre;pointer-events:none;margin:0;padding:0}
.in{position:absolute;margin:0;padding:0;border:0;outline:0;background:transparent;box-sizing:border-box;font-kerning:none}
textarea.in{resize:none;overflow-y:auto;overflow-x:hidden;white-space:pre-wrap;word-wrap:break-word}
textarea.in::-webkit-scrollbar{width:0}
.in::placeholder{color:#5a6aa6;opacity:1}
.hit{position:absolute;background:transparent}
.head{cursor:move}
canvas.a{display:block}
.sh{position:absolute}
.px{image-rendering:pixelated}
.clip{overflow:visible}
.rsz{cursor:nwse-resize}
.bar{cursor:move}
.lk{cursor:pointer}
</style></head><body><div id='root'><div id='veil'></div><div id='stage' tabindex='-1'></div></div><script>
var LO={area:\[192,192],arr_dn:\[47,41],arr_up:\[47,41],band:\[832,65],btn_focus:\[328,105],btn_idle:\[291,74],btn_off:\[291,74],btn_on:\[291,74],dbrule:\[1316,74],gmark:\[43,43],hexa:\[57,49],hintband:\[649,43],key_ctrl:\[53,36],key_enter:\[53,36],key_esc:\[53,36],key_sq:\[38,38],pill:\[503,53],pointer:\[60,60],popup:\[192,192],ring:\[18,18],row_brk:\[604,93],row_idle:\[569,60],row_on:\[569,60],scr_thumb:\[8,16],scr_track:\[5,13],secrule:\[423,7],sel1:\[32,32],sel2:\[32,32],sel3:\[32,32],sel4:\[32,32],win:\[192,192],winbar:\[315,49]};
var MET_CH=\[32,33,34,35,36,37,38,39,40,41,42,43,44,45,46,47,48,49,50,51,52,53,54,55,56,57,58,59,60,61,62,63,64,65,66,67,68,69,70,71,72,73,74,75,76,77,78,79,80,81,82,83,84,85,86,87,88,89,90,91,92,93,94,95,96,97,98,99,100,101,102,103,104,105,106,107,108,109,110,111,112,113,114,115,116,117,118,119,120,121,122,123,124,125,126,160,161,162,163,164,165,166,167,168,169,170,171,172,173,174,175,176,177,178,179,180,181,182,183,184,185,186,187,188,189,190,191,192,193,194,195,196,197,198,199,200,201,202,203,204,205,206,207,208,209,210,211,212,213,214,215,216,217,218,219,220,221,222,223,224,225,226,227,228,229,230,231,232,233,234,235,236,237,238,239,240,241,242,243,244,245,246,247,248,249,250,251,252,253,254,255,256,257,258,259,260,261,262,263,264,265,266,267,268,269,270,271,272,273,274,275,276,277,278,279,280,281,282,283,284,285,286,287,288,289,290,291,292,293,294,295,296,297,298,299,300,301,302,303,304,305,306,307,308,309,310,311,312,313,314,315,316,317,318,319,320,321,322,323,324,325,326,327,328,329,330,331,332,333,334,335,336,337,338,339,340,341,342,343,344,345,346,347,348,349,350,351,352,353,354,355,356,357,358,359,360,361,362,363,364,365,366,367,368,369,370,371,372,373,374,375,376,377,378,379,380,381,382,383,8208,8209,8210,8211,8212,8216,8217,8218,8220,8221,8222,8224,8225,8226,8230,8240,8249,8250,8364,8482,8592,8593,8594,8595,8596,8597,9650,9660,9664,9654,9733,9734,215,247,8734,8776,8800,8804,8805];
var ADV={bold16:'458bafb5778b5758aaaaaaaaaa66bcb9dbbbbaacc5abaecdadbabcbfbba888aa59a9a98aa55a5eaaaa788a9d999868c459bbb697d78c7d77c6659a46688efe9bbbbbbfbaaaa5555ccdddddadccccbaa999999f999995555aaaaaaab9aaaa9a9b9b9b9b9b9b9b9bdcba9a9a9a9a9cacacacacadb555555555588a5baaa5a5a8b8b8cacaca8cadadadahgb7b7b7a8a8a8a8b8bbc8cacacacacacafdb9ba9a9a9877b8g555889896fl55de888888gggg88ab8ccbb',bold18:'569cchd5779d6869cccccccccc67dedafdcddbced6bdbgdfcfcccddhdcc999bb5ababa8bb56b5gbbbb899baeaaa969d56acdc6a8f89d8f88e776bc57799gggaddddddgdbbbb6666edfffffbfddddccbaaaaaagaaaaa5555bbbbbbbcbbbbbabadadadadadadadadfecbababababaebebebebdbfc656565656599b6dbbb5b5b9c9d9dbdbdb9dbfbfbfbjic8c8c8c9c9c9c9c9ccd9dbdbdbdbdbdbhecaccacaca988c9i55699a9a6ho66ff999999iiii99bc9dedd',bold20:'67aedje688be696adddddddddd77efechedeeddff6cedifhdheddfejeedaaadc6bcbcb9cc66c6hcccc9aacbgbbba7ae67bdee7b9h9af9h99f886cd588aaiiiceeeeeeiedddd6666ffhhhhhcgffffedcbbbbbbibbbbb6666cccccccecccccbcbebebebebebebebegfddbdbdbdbdbfcfcfcfcfche6666666666aac6eccd6d6dadae9fcfcfcafchchchclke9e9e9dadadadadadefafcfcfcfcfcfcjgebedbdbdba99eak667aabab7jq66ghaaaaaakkkkaaceaffee',bold21:'67beejf699bf797beeeeeeeeee78fgfcifeffddgf6dfdigiehfeeffkfeeabadd6cdbdcadd67d6idddd9badbhcccb7bf67cefe7c9iabf9i99g886ce588abijjcffffffjfdddd6666ggiiiiidhffffeedccccccjbcccc6666dddddddfcddddcdcfcfcfcfbfbfbfbfhgedcdcdcdcdcgdgdgdgdfdie6666666666bbd7fddd6d6daeafagdgdgdbgdidididmlf9f9f9ebebebebeaeffafdfdfdfdfdfdkheceecececb99ebl667bbcbb8kr77hibbbbbbllllbbdfbggff',bold22:'67cfekg799cf797beeeeeeeeee88ghgdigfggeehg7dgejgieifefgflgfebbbed7cecedaed67d6jddeeabbdchcccb8bg67dfff8dajabg9ja9h887de698bbjkkdggggggkgeeee7777hgiiiiidiggggfedcccccckcdddd6666dddddddfdddddcecgcgcgcgcgcgcgcgihfedededededhehehehegdif7676767676bbd7gdde6e6ebfagagdgdgdbgdidididomfafafaebebebebfbffgbgdgdgdgdgdgdlhfcfecececb99fbm667bbccc8kt77ijbbbbbbmmmmbbdfbghgg',bold24:'78dgfmh7aadh8a8cffffffffff89hihekhghhffji7ehflikgkhggihnhhgcccff7dfdfebff78e7lfeffbccedjdddc8ch78eghh8ebkbciakbai997eg6a9cclmmehhhhhhmhffff7777iikkkkkfjiiiihgfddddddmdeeee7777efeeeeeheeeeedfdhdhdhdhdhdhdhdhjigfefefefefejfjfjfjfifkg7777777777cce8heef7f7fcgbhbifififcifkekekeqnhbhbhbgcgcgcgcgcghhcieieieieieienjhdhgdgdgdcaagco778ccddd9mv88jlccccccooooccfhciihh',bold26:'79eihoj8bbei8b8dhhhhhhhhhh9ajkjfmihjighkj8gignjmhlihhjiojihdddhg8egegfcgg78g7nggggcddgelfeed9dj79fhii9fcmcdjbmcbkaa8fh7aaddnonfiiiiiiojgggg8888kjmmmmmgljjjjihgeeeeeeoeffff7777gggggggifggggegeieieiejejejejeilkhgfgfgfgfgfkgkgkgkgjgmi8787878787ddg8iggg7g7gdhcjcjgjgjgdjgmgmgmgspicicichdhdhdhdhdhijdjgjgjgjgjgjgolieihehehedbbidq889ddeee9oy88lmddddddqqqqddgidjkjj',bold27:'79eihpj8bbej9c9ehhhhhhhhhhaajljgnjijjhhlk8gjhokmimjiikjpjjidedhg8fhfhfdhh89g8nhghhcedgflfffe9ej79gijj9fcncekcncblaa8gh7badeooogjjjjjjpjhhhh8888lkmmmmmhmkkkkjihffffffofffff8888ghgggggjgggggfhfjfjfjfjfjfjfjfjmlihfhfhfhfhflhlhlhlhkhni8888888888eeg9jggh8h8hdidjdkhkhkhekhmgmgmgtqjcjcjcieieieieidijkdkgkgkgkgkgkgpljfjifififeccier889eefefapz88mneeeeeerrrreehjekljj',bold28:'89fjiqk9bbfj9c9eiiiiiiiiiiaaklkgnkjkkiimk9hkiplninjijlkqkjidedih9ghfhgdhh89h8ohhhhcedhfmgffeaek89gjkjagdodekcocclbb9hi7bbeepppgkkkkkkpkiiii9999llnnnnnhnlllljihggggggpfgggg8888hhhhhhhjghhhhfhfkgkgkgkfkfkfkfknljigigigigigmhmhmhmhkhnj9898989898eeh9khhi8i8iejdkdlhlhlhelhnhnhnhurjcjcjcieieieiejdjjkdlhlhlhlhlhlhqmjfjifififeccjes889eegffaqB99noeeeeeesssseehjellkk',bold29:'89fkjrl9ccfk9d9fjjjjjjjjjjablmlholjllijml9hliqmojokjjlkrlkjefeii9gigiheii89h8pihiidfehgngggfafl89hjkkahdodfldodcmbb9hj7cbefpqqhllllllqliiii9999mmoooooinllllkjiggggggqghhhh8888hihhhhhkhhhhhgiglglglglglglglglomjihihihihihmimimimiliok9898989898ffh9lhhi8i8iejelemimimifmiohohohvskdkdkdjfjfjfjfjejklelhlhlhlhlhlhrnkgkjgjgjgfddkft88affgfgarC99npffffffttttffikfmmll',bold30:'8agkjsl9ccgladafjjjjjjjjjjbbmnmhplklljjnm9iljqmpjpljkmlsllkefeji9hjgjheji99i9qiijjdfeigohhhfbfm8ahkllbhepefmdpddnbb9ij8cbffqrrhllllllrljjjj9999nmpppppiommmmljihhhhhhrghhhh9999iiiiiiilhiiiihjhlhlhlhlglglglglonkjhjhjhjhjhnjnjnjnjmipk9999999999ffi9liij9j9jekelemimimifmipipipiwtldldldjfjfjfjfkeklmemimimimimimisolhlkhkhkhfddkfu99affhggbsD99oqffffffuuuuffilfmnll',bold32:'9ahmlunaddhmaeagllllllllllbcnonjrnlnnklpnajnksorlqmllnmunmlfgfkjaikhkifkk9aj9skjkkegfjhpiiigbgn9ailmmbierfgnereeoccajl8dcggsttjnnnnnntnkkkkaaaaoorrrrrkqnnnnmlkiiiiiithiiii9999jkjjjjjmjjjjjikininininhnhnhnhnqolkikikikikipkpkpkpknkrma9a9a9a9a9ggjanjjk9k9kflfnfokokokgokrjrjrjyvmememelglglglglflmnfnjnjnjnjnjnjupmimlililigeemgw99bggihibuGaaqrggggggwwwwggkmgoonn',bold34:'9binmwoaeeiobfbhmmmmmmmmmmcdoqoktonoommqpalomupsmsomnpowonmghgmlajliljgllabkaulkllfhgkjrjjjicip9bknoncjftfipftfeqddbkm9edhiuvukoooooovommmmaaaaqpssssslrppppnmljjjjjjvijjjjaaaaklkkkkkokkkkkjljojojojoioioioiosqnmjmjmjmjmjqlqlqlqlplsnaaaaaaaaaahhlbokkmamalgngogplplplhplskskskAxofofofmhmhmhmhngnopgpkpkpkpkpkpkwrnjnmjmjmjhffnhyaabhhjijcwIbbrthhhhhhyyyyhhlohpqoo',bold35:'abionwpbeeiobfbinnnnnnnnnncdprpktpnppmmrqblpmvqtntonnqoxponhihmlbkmjmkgmlablaullmmgihljskjjicipabknpockgugiqfugfrddbln9edhivwvkppppppwpmmmmbbbbrqtttttlsqqqqonlkkkkkkwjkkkkaaaallllllloklllljmjpkpkpkpjpjpjpjpsrnmkmkmkmkmkrmrmrmrmqltobababababaiilbpllmamamhnhphqlqlqliqltltltlByogogognininininhnophqlqlqlqlqlqlxsojonjnjnjiffoizaaciijijdxKbbsuiiiiiizzzziiloiqrpp',bold36:'acjpnxqbffjpcgcinnnnnnnnnnddqrqluqoqpnnsqbmqnwrunupnoqpyqpohihnmbkmkmkhmmablavmmmmgihmkskkkjdjqacloppdlgugjqgugfreebln9eeijwxwlqqqqqqxqnnnnbbbbsruuuuumtqqqqpnmkkkkkkxkkkkkaaaammmmmmmplmmmmkmkqkqkqkqkqkqkqkptsonknknknknksmsmsmsmqmuobababababaiimbqllnananhohqhrmrmrmirmumumumCzpgpgpgninininiohopqhqmqmqmqmqmqmyspkpokokokiggpiAbbciikjkdxLbbtviiiiiiAAAAiimpirrqq',bold37:'acjpoyqbffjqcgcjoooooooooodersrmvqpqqnotrbmqnxsvovqoprqzqqoijiomblnknlhnnbcmbwnmnngjimktlkkjdjraclpqqdlhvhjrgvggseebmo9feijwyxmqqqqqqyqnnnnbbbbssvvvvvnurrrrqonllllllykllllbbbbmnmmmmmqmmmmmknkqlqlqlqkqkqkqkquspnlnlnlnlnltntntntnrnvpbbbbbbbbbbjjmcqmmnbnbnipiqisnsnsnjsnvmvmvmEAqgqgqgojojojojpipqrirmrmrmrmrmrmztqkqokokokjggpjBbbcjjljkdyMccuwjjjjjjBBBBjjnqjssqq',bold38:'bckqozrcggkqcgcjoooooooooodertrmwrprrootscnroxswpvqppsrArqpijionclolomionbcnbxnnoohjinlulllkdkrbcmprqdmhwhksgwhgtffcnpaffjkxyymrrrrrrzroooocccctswwwwwnvssssqpnllllllylmmmmbbbbnnnnnnnqmnnnnlnlrlrlrlrlrlrlrlrvtpomomomomomtotototosnwqcbcbcbcbcbjjncrnnoboboipirisnsnsnjsnwnwnwnFBqhqhqhpjpjpjpjpipqsisnsnsnsnsnsnAuqlqplplpljggqjCbbdkklklezOccvwjjjjjjCCCCjjnqjstrr',bold40:'bdlrqBtcgglsdhdkqqqqqqqqqqeftutnysrtspqvtcospzuxqxsqrtsCssqjkjpocmpmpnjpobdobzooppikjomwmmmleltbdnrsseniyilthyihuffcoqagfklzAAnssssssAtppppccccvuxxxxxowttttsqpmmmmmmAmnnnnbbbbooooooosnoooompmsmsmsmtmtmtmtmswvrpnpnpnpnpnvpvpvpvptoyrcbcbcbcbcbkkodsoopbpbpjrjtjuououokuoxoxoxoHDsisisiqkqkqkqkrjrstjtotototototoCwsmsqmqmqmkhhrkEccdllmlmeBQddwykkkkkkEEEEkkoskuutt',bold43:'cemtsEvdiinuejemssssssssssfgvxvpAvtvursxvdqvrCwAsAustwuEvuslmlrqdornrokrqceqcBqqrrjmlqnyooomfmvceptuufpjAkmvjAjixggdqsbhglmCDDpvvvvvvDvrrrrddddxwAAAAAqzwwwwusqooooooDnooooccccqqqqqqqupqqqqorovovovovnvnvnvnuzxtrororororoxrxrxrxrvqAtdcdcdcdcdcmmqevqqrcrcrltkvkwqwqwqmwqAqAqAqKGujujujsmsmsmsmtltuvlwqwqwqwqwqwqEyuousososomjjtmHddemmonofEUeezBmmmmmmHHHHmmqumwxvv',bold45:'cfovtGweiiovejenttttttttttghwywqCwuwwttzxerwsEyBtBvtuxvGwvtmnmtrepsosqlssderdDsrssknmroApppngnwcfquwvgqkCknxjCkjyhhertcihmnDFEqwwwwwwFwtttteeeeyyBBBBBsAxxxxvtsppppppFoqqqqddddrsrrrrrvqrrrrpspwpwpwpwowowowowByutqtqtqtqtqzszszszsxsCvededededednnrewrrsdsdsmulwlysysysnysBrBrBrMIvkvkvktntntntnumuvxmxrxrxrxrxrxrGAvpvtptptpnjjvnJddfnnpopgGXeeACnnnnnnJJJJnnsvnyyww',bold48:'dgpxvJyfkkpxflfovvvvvvvvvvhiyAysEywyyuvBzftyuGAEvExvwzyJyxvnonvtfruqurnutefteGttuulontqCrqqphpzdgswyxhrmEmpzlElkAiifsvcjinpGIHsyyyyyyIyuuuuffffBAEEEEEtDzzzzxvtrrrrrrIqrrrreeeetttttttxsttttquqyryryryqyqyqyqyDBwurururururBuBuBuBuztExfefefefefeootfyttueueunwnynAtAtAtoAtEtEtEtPLxlxlxlvovovovownwxznztztztztztztJCxqxvqvqvqollxoMeegpprpqhJ~ffDFooooooMMMMootxoAAyy',bold51:'ehrzxLAgllrzgmgqxxxxxxxxxxijBDBuHAyAAwxDBgvAwJCGxGzxyBAMAzxpqpwvgswswtowvfgufIvvwwnqpvsEsssqiqBehtyAzitnHnqBmHnmDkkguxdkkpqJKKuAAAAAAKAwwwwggggDCGGGGGvFBBBBzxvssssssKsttttffffvvvvvvvzuvvvvswsAsAsAsAsAsAsAsAFDywtwtwtwtwtDwDwDwDwBvHzgfgfgfgfgfqqvgAuuwfwfwpyoAoCvCvCvqCvGvGvGvTOznznznxqxqxqxqypyzBpBvBvBvBvBvBvMEzszxsxsxsqmmzqPffhqqsrsiL~ggFIqqqqqqPPPPqqvzqCDAA',hint16:'456b9db4668c4758aaaaaaaaaa66bcbadaaab99bb5899dbbaca9abaeaaa888a94998988995685d999978898c889868b458aaa687dacb7d76c6649a576acdddaaaaaaada99995545cbbbbbb9cbbbbaaa999999e8888855459999999c99999898a9a9a9a8a8a8a8bbca9898989898b9b9b9b9b9da5555555555da8598895959797a7b9b9b9bb9b9b9b9dfa7a7a798989898a8a8a8b9b9b9b9b9b9eca8aa9a9a974798f444777997gh66begcgcgcgggggg9cecccc',hint18:'567cafc4779d5859bbbbbbbbbb77cecbfcbbcbacc6abafcdbdbabccgbbb898ba4aa9a99aa6696eaaaa899a9e99a969c569bcb698fbdc8f87e774ab577bdfffbccccccebbbbb5556dcdddddadccccbbbaaaaaag999995556aaaaaaadaaaaa9a9cacacab9b9b9b9cddcb9b9b9b9b9cacacacacaec6666656666fb96b99a5a5b8b8c8cacacaccadadadafhb8b8b8a9a9a9a9b9b9c9cacacacacacageb9bbababa848a9h555888aa8ij66cgidididiiiiiiadfdeee',hint20:'568ebge577af696acccccccccc77dfdcgdccdcbee6bccgeececbdddhccc9a9cb5bcacaabb67a6gbbbb9aabafaaba7ad56acdc7a9gded9g98f885bd688degggcddddddgccccc6656feeeeeeceddddcccbbbbbbhaaaaa6656bbbbbbbfbbbbbabadbdbdbcacacacadefdcacacacacaebebebebebgd6666666666gcb6caac6c6c9c9d9ebebebdebebebebhic9c9c9babababadadadadbdbdbdbdbdbhfcaccbcbcb959b9j556999bb9kl77ehkfkfkfkkkkkkcfhffff',hint21:'678eche588bf6a6adddddddddd88egedhdddeccee7bcchefdfdcdedidddaaadc5bcacbbcc77b7gcccc9abcbgbbbb7be67bded7b9hdfeaha8g885cd698dfhhhdddddddhdcccc6667fefffffcfeeeeddcbbbbbbiabbbb6656cccccccfcccccbcbdbdbebdadadadaeffecbcbcbcbcbecececececgd7676667677hdb7cbbc6c6c9c9d9ecececeecfcfcfcijd9d9d9cacacacadbdbebececececebecigdbddbdbdb95acak666999ccalm77eilflflfllllllcfigggg',hint22:'679fcif588bg6a6beeeeeeeeee88fhfeieddeddff7cddifgdgdceeejddeabadc5cdbdcbcd78c7hccddabbcchbbcb8bf67beee8baiegeaia9h885ce698egiiideeeeeeiddddd6667gfgggggdgeeeedddccccccjbcccc6667cccccccgcccccbdbecececdbdbdbdbeggedcdcdcdcdcfcfcfcfcfdhe7777777777idc7dcbd6d6dadaeafcfcfcffcgcgcgcikdadad9cbcbcbcbebebebececececececjhdbdececec95acal666aaacdamn88fjmgmgmgmmmmmmdgjghhh',hint24:'68agekh699ci7b7cffffffffff99gigfkfefgeegg8deekghehfdfgflfffbcbed6decedcee79d7jedeebccddicddc8cg68cfgf8cbkfhgbkbai995ef7a9fhkkkeffffffjfeeee7768hghhhhhehggggffeddddddlcdddd7767dedddddiedddddedfdfdgdfcfcfcfcghhgedededededgegegegegejf8787778787kfd8edce7e7ebebfbgegegeggehdhdhdkmfbfbfadcdcdcdcfcfcfcgdgdgdgdgdgdlifdffdfdfda6bdbn667aabdebop88gloioioiooooooeikiiii',hint26:'78aifli699dj7c7cgggggggggg99hkhglhgghffii8efflijgjgeghhmgggcccgf6efdfedff89e8kfeffcddfekdeed9di78dghg9eclgjhclcakaa6fg7bagjlllghhhhhhlgffff8878jijjjjjfjhhhhggfeeeeeemdeeee8878ffeeeeejfffffefehehehegdgdgdgdhjjhfefefefefeifififififkh8888888888lge8fedf7f7fcfbhbifififhifjejejemogcgcgbededededgdgdhdhfhfhfhfhehfmkgeggegegeb6cecp777bbcefcqr99inqjqjqjqqqqqqfjmjkkk',hint27:'79bifmj6aaek8d8dhhhhhhhhhhaaikihmhghigfji9eggmjjgkgfhihngghdddgf6egdgeeff8ae8lffggcdefeleeee9ei79ehih9ecmhjidmdbkaa6fh8bahjmmmghhhhhhmhgggg8879kjjjjjjgkiiiigggeeeeeendeeee8878fffffffkfffffefeheheiehdhdhdhdijkigegegegegejfjfjfjfiflh8898889898mge9geeg8g8gcgchcjfjfjfijfjfjfjfnpgcgcgcfdfdfdfdheheheififififieifnlgegheheheb7cfdq778cccfgcrs99inrkrkrkrrrrrrgknkkkk',hint28:'89bjgnj7aael8d8dhhhhhhhhhhaajljhnihhiggjj9fggnjkhkhfiiiohhhdddhg7fgegfegg9af9mggggdeegfmeffeaej89ehihafcnikidndblbb6gi8bbiknnnhiiiiiimhgggg8879kjkkkkkgkiiiihhhffffffoeffff8879ggggggglgggggfgfifififheheheheikkigfgfgfgfgfjgjgjgjgjgmi9999989999nhf9gffg8g8gcgcicjgjgjgijgkgkgkgnqhdhdhcfefefefeieieieigigigigifigomhfhhfhfhfc7dgdq778ccdggdstaajoskskskssssssglollll',hint29:'89bkgok7bbfl8e8eiiiiiiiiiibajmjiojhijhhkk9fhhoklhligijjpiiieeehg7fhehffgh9af9ngghhdefgfmffgfafk89fijiafdoiljeoebmbb7gi8cbilooohjjjjjjnihhhh8889lklllllhljjjjiihffffffpeffff9989ggggggglgggggfhfjfjfjfieieieiejlljhfhfhfhfhfkgkgkgkgkhnj9999999999oif9hffh8h8hdhdjdkgkgkgjkglglglgorididicgegegegeififjfjgjgjgjgjfjgpmifiigigigc7dger888dddghdtuaakptltltltttttthlpmmmm',hint30:'8ackhpl7bbfm8e9ejjjjjjjjjjbbknkjpjiikihlk9gihollimihjkjqiiieeeih7ghfhgfhh9bg9ohhhheffhgnfggfafk8afijjagdojmkeoecnbb7hj9cbjmpppijjjjjjoiiiii998amllllllhmkkkkiiiggggggqfgggg9989hhhhhhhmhhhhhghgjgjgkgififififklmkigigigigiglhlhlhlhkhoj999999a999pigaiggh8h9ididjdlhlhlhklhlhlhlhpsieieidhfhfhfhfjfjgjfkhkhkhkhkgkhqnigiigigigd7ehes888dddhheuvbblqumumumuuuuuuhmpmnnn',hint32:'9admiqm7ccgn9f9fkkkkkkkkkkcclolkqkjkljimmahjjqmnjnjiklkskkkfffji8hjgjhgiiabhapiiiieggihpghhgbgm9agklkbheqknlfqfdocc7ik9dcknqqqjkkkkkkpkjjjj999anmnnnnninllllkkjhhhhhhsghhhh998aiiiiiiiniiiiihihkhkhlhkgkgkgkglnnljhjhjhjhjhmimimimimiplaaaaaaaaaaqjhajhhj9j9jejelemimimilminininirtjejejeigigigigkgkhlglililililhlispkhkkhkhkhe8fifu889eeeiifwxbbmswnwnwnwwwwwwinroooo',hint34:'9bdnjsn8cchp9gagllllllllllccnqnlsmklmkjnnbikksnokpljmmmtlllgggkj8ikhkihjjbcibrjjkkfhhjiqhiihchn9bhlmlcifslomgsgdqdd8jlaedlossslmmmmmmrlkkkkaa9bpnoooookpmmmmllkiiiiiithiiiiaa9ajjjjjjjpjjjjjijimimimilhlhlhlhmopmkikikikikinjnjnjnjnjrmbababababbslibkiikakakfkfmfnjnjnjmnjojojojsvlflflfjhjhjhjhmhmimhmjmjmjmjmimjtqlillililie8gjgw999fffjkgyzccntypypypyyyyyykptpqqq',hint35:'9beokto8ddiqagahmmmmmmmmmmddnqnmtmllnlkoobjlktoplpljmnmullmghglk8jkhkiikkbcibrkjkkghikiriijicio9bilnmcigtmpngtgeqdd8kmaedmptttlmmmmmmslllllaa9bpopppppkpnnnnllljjjjjjuhiiiiaa9bkkjjjjjqkkkkkikimjmjnjlhlhlhlhnppnlililililiokokokokokrmbbbbbbbbbbtlibliikakalglfmfokokoknokpjpjpjtwlglglfjhjhjhjhmimininknknknknjnkurlilmjmjmjf9gjhx99affgjkgzAccouzqzqzqzzzzzzkquqqqq',hint36:'aceokup8ddiqahahmmmmmmmmmmddoromunmmollpobjlltpqmqmknonvmmmhhhmk9jliljiklbdjbskkllgiikjsijjjcjoacimnmcjgtnqohtheree8knafenquuumnnnnnntmllllaaabqpqqqqqlqoooommljjjjjjvijjjjbb9bkkkkkkkqkkkkkjljnjnjnjmimimimioqqnljljljljljpkpkpkpkolsnbbbbbbbbbbtmjcljjlalalglgngpkpkpkopkqkqkqkuxmgmgmfkikikikininjniokokokokojokvsmjmmjmjmjf9gkhy99agggklgABddpvAqAqAqAAAAAAlqurrrr',hint37:'acfpluq9ddjrahbinnnnnnnnnnddpspnuomnomlppckmmupqmrmknoownnnhihml9kliljjllbdjbtllllhijljsjjkjdjpacjnondjgunrohuhfsee8lnbfenruuumooooootnmmmmbbacrpqqqqqlroooonnmkkkkkkwijjjjbbablllllllrllllljljokokokninininioqromjmjmjmjmjplplplplpltocbcbbbcbcbunkcmjjmamamgmgogplplploplqlqlqlvymhmhmgkikikikinjnjojololololokolwsnjnnknknkg9hlhzaaagghllhBCddpwBrBrBrBBBBBBlrvssss',hint38:'acfqlvq9eejsbibiooooooooooeeptpovonnpmmqqckmmvqrnrnlopoxnnniiinl9kmjmkjlmcdkcullmmhjjlktjkkkdkqacjnpodkhvorpiviftee9lobgeorvvvnoooooounmmmmbbacsqrrrrrmsppppnnnkkkkkkxjkkkkbbaclllllllsmllllkmkokokpknjnjnjnjprspmkmkmkmkmkqlqlqlqlqmuocccccbccccvnkcmkkmbmbmhmhohqlqlqlpqlrlrlrlwznhnhngljljljljojokojplplplplpkplxtnknnknknkg9hliAaabhhhlmhCEddqxCsCsCsCCCCCCmswsttt',hint40:'bdgrnxs9ffktbjbjppppppppppferurpxqopqnnrrdlnnxrtotompqqzoopjjjomalnknlknncelcvnmnnikkmlvklllelrbdkpqpelixptqjxjguff9npbgfptxxxoqqqqqqwpnnnnccbdtrtttttntqqqqooollllllzkllllccacmnmmmmmtnmmmmlnlqlqlqlpkpkpkpkqttqnlnlnlnlnlrnrnrnrnrnvqdcdcccdcdcxoldnllnbnbniniqhrnrnrnqrntmtmtmxBoioiohmkmkmkmkpkplqkqmqmqmqmqlqmzvoloplplplhaimjCbbbhhimniEGeerzEtEtEtEEEEEEntyuuuu',hint43:'cehtozuaggmwckclrrrrrrrrrrggtwtrzrqqspputenppzuvqvqorsrBqqqklkqoanplpnmopdfmdyooppjlmomxmmnmfmtcemqsrfmjzrvskzkhwggaorcigrvzzzqrrrrrryqppppccbevuvvvvvpvssssqqqnnnnnnBlnnnnddbdooooooowooooompmrnrnsnqlqlqlqlsvvspnpnpnpnpnuouououotpysededddededzqnepmmpcpcpjpjsjuououosuovovovoADqjqjqiololololrmrmsmsososososnsoBxqmqqnqnqnibkokFbbcjjjopkHJfftBHvHvHvHHHHHHpwAwwww',hint45:'ceivpBvbggnxdldmssssssssssgguyusBtrsuqqvueoqqBvwrwrptutDrrslmlrpboqmqonpqegoezppqqkmnpoznoonfnucenstsfnkBswulBliyhhapsdihswBBBrttttttAsqqqqddcexvwwwwwqxuuuurrrooooooDmooooddcepppppppxpppppoqotototosmsmsmsmuwxtqoqoqoqoqovpvpvpvpuqzteeeeeeeeeeBrofqonqdqdqkqktkvpvpvpuvpwpwpwpCFrkrkrjpmpmpmpmtntntnupupupupuoupDzrorsososojblplHccdkkkpqlJLggvDJxJxJxJJJJJJqxCxyyy',hint48:'dfjxrDxbhhpzdmenuuuuuuuuuuhhwAwuEvttwsrxwfpssDxytztruvvFttunnntrbqsosporrfhpfCrrssmoorpBopqphpwdfotvuhplDuzvmDmjAiibruekiuzDDDtvvvvvvCtsssseedfzxyyyyyszvvvvtttqqqqqqFoppppeecfrrrrrrrzrrrrrpspvqvqvqtotototowyzvspspspspspxrxrxrxrwrCvfffffeffffDtpgsppseseslslvlxrxrxrwxryryryrEItmtmtlrorororououpvpvrvrvrvrvqvrFBtptuququqkcmrnJdddllmrsmMOhhxGMzMzMzMMMMMMszFAAAA',hint51:'egkztGzcjjqBeoeowwwwwwwwwwjiyCywGxvvyutzygruuGzAvBvswxxIvvvooovtcrtptrqttgirgEtsttnpqtrDqrrqiqyegqvxwirnGwBxoGokCjjbtweljwBGGGvxxxxxxFvuuuuffegBzAAAAAtBxxxxvvurrrrrrIprrrrffdgttsssssBtttttrtrxrxrxrvpvpvpvpyABxurururururztztztztytExgggggfggggGvrgurqueueunumxmztztztyztAsAsAsHLvnvnvmspspspspwqwqxqxtxtxtxtxrxtIDvrvvrvrvrmdnsoMddemmnstnPRiizIPBPBPBPPPPPPtBHCCCC',reg16:'458bafb5778b5758aaaaaaaaaa66ccc9dbbbbaacc5abaecdadbabcbfbbb888aa59a9a97aa4594eaaaa788a9d999868b459bbb697e78c7e77c6659a46688eee9bbbbbbfbaaaa5555ccdddddadccccbaa999999f999994444aaaaaaab9aaaa9a9b9b9b9b9b9b9b9bdcba9a9a9a9a9cacacacacadb545454545488a5b99a4a4a7b7b7cacaca8cadadadahgb7b7b7a8a8a8a8b8bbc8cacacacacacafdb9bb9b9b9877b8g555889896fl55de888888gggg88ab8ccbb',reg18:'569cchd5779d6869cccccccccc67dedafdcddbced5bdbgefcfcccddhdcc999bb5ababa8bb56b5gbbbb899baeaaa969d56acdc6a8f89d8f88e775bb47799gggaddddddgdbbbb5555eefffffbeddddccbaaaaaagaaaaa5555bbbbbbbdabbbbabadadadadadadadadeecbababababaebebebebdbfc555555555599b6dbbb5b5b8c8d8ebebeb9ebfbfbfbjic8c8c8c9c9c9c9c9ccd9dbdbdbdbdbdbhecaccacaca988c9i55699a9a6gn55ff999999iiii99bd9eedd',reg20:'66aedie688ae696adddddddddd77efechedeeddgf6cedifhdheddfejeedaaadc6bcbcb9cc66c6hcccc9aacbgbbba7ae66bdee7b9h9af9h98f886cd588aahiiceeeeeeiedddd6666ffhhhhhcgffffedcbbbbbbibbbbb6666cccccccecccccbcbebebebebebebebegfddbdbdbdbdbgcgcgcgcfche6666666666aac6eccd6d6d9d9e9fcfcfcafchchchclke9e9e9dadadadadadef9fcfcfcfcfcfcjgebedbdbdba99eak667aabab7iq66ghaaaaaakkkkaaceaffee',reg21:'67bedjf699bf797adddddddddd78fgfcifeffddgf6dfdigieheeeffkfeeaaadd6cdbdcadd67c6idddd9aadbgcbbb7bf67cefe7c9i9af9i99g886cd588aaijjcffffffjfdddd6666ggiiiiidhffffeedccccccjbcccc6666dddddddfcddddbdbfcfcfcfbfbfbfbfhgedcdcdcdcdcgdgdgdgdfdie6666666666bbd7fccd6d6daeafagdgdgdbgdidididmle9e9e9eaeaeaeaeaeefafdfdfdfdfdfdkgebeebebebb99ebl667aacbb7jr66hibbbbbbllllbbdfbggff',reg22:'67bfekg799cf797beeeeeeeeee88ghgdjgfggeehg7dgejhieifefgflgfebbbed7cececaed67d6jddeeabbdchcccb8bg67dfff8cajabg9ja9h887de598bbjkkdggggggkgeeee7777hhiiiiidiggggfedcccccckccccc6666dddddddfdddddcdcgcgcgcgcgcgcgcgihfececececechehehehegdif7676767676bbd7gdde6e6eafagahdhdhdbhdidididnmfafafaebebebebfbffgagdgdgdgdgdgdlhfcfecececb99fbm667bbcbc8ks77ijbbbbbbmmmmbbdfbhhgg',reg24:'78cgfmh7aadh8a8cffffffffff89hihekhghhffji7fhflikfkhggihmhggbcbfe7dfdfebff77e7lfeffacbedjdddc8ch78eghg8ebkbciakbai997ef699cclmlehhhhhhmhffff7777iikkkkkfjiiiigffddddddmdeeee7777efeeeeeheeeeedfdhdhdhdhdhdhdhdhjigfefefefefejfjfjfjfifkg7777777777ccf7heef7f7fbgbhbifififcifkekekeqohahahagcgcgcgcgbggibieieieieieiemjgdggdgdgdcaagco778ccdcd8mv77jlccccccooooccfhciihh',reg26:'78dihoi8bbei8b8dhhhhhhhhhh9ajkjfmihjighkj8gignkmhmihhjiojihcdcgg8egegfcgg78f7nggggbdcgekeeed9dj78fhii9fbmcdjbmbbkaa8fh6aaddnnnfiiiiiiojgggg8888kkmmmmmgljjjjihgeeeeeeoeffff7777gggggggifggggegeieieiejejejejeilkhgfgfgfgfgfkgkgkgkgjgmi8787878787ddg8iffg7g7gchcjckgkgkgdkgmgmgmgsqibibibhdhdhdhdhchijcjgjgjgjgjgjgokieihehehedbbidq779ddeee9oy88lmddddddqqqqddgidkkjj',reg27:'89eihpj8bbej9c9dhhhhhhhhhh9aklkgnjijjhhlk8gjhoknhmjhikjpjjidddhg8fhfhfdhg88g8ngghhcddgflfffe9ej89fijj9fcncdkcncblaa8gh7baddnoogjjjjjjpjhhhh8888lknnnnngmkkkkjhgffffffpfffff8888gggggggjgggggfhfjfjfjfjfjfjfjfjllihfhfhfhfhflhlhlhlhkgni8888888888eeg8jggh8h8hdicjckgkgkgekgngngngtrjcjcjchdhdhdhdidiikdkgkgkgkgkgkgpljfjifififeccier889ddfef9pz88mneeeeeerrrreegjekljj',reg28:'89ejiqk8bbfk9c9eiiiiiiiiiiaakmkgokjkkiimk8hkiplninjijljqkjidedih8fhfhgdhh89h8ohhhhcedhfmgffeaek89gjkjagcodelcoccmbb8gi7bbeeoppgkkkkkkqkiiii8888llnnnnnhnlllljihffffffpfgggg8888hhhhhhhkghhhhfhfkfkfkfkfkfkfkfkmljigigigigigmhmhmhmhkhnj8888888888eeh9khhi8i8idjdkdlhlhlhelhnhnhnhusjcjcjcieieieiejdjjkdlhlhlhlhlhlhqmjfjifififeccjes889eefffaqA99noeeeeeesssseehkelmkk',reg29:'89fkjrl9ccfk9c9ejjjjjjjjjjablmlhokjllijml9ikiqmojokjjlkrlkjeeeih9gigigeii89h8pihiideehgngggfafl89hjkkagdpdelcpdcmbb9hi7bbeepqqhkkkkkkqliiii9999mmoooooinllllkjiggggggqggggg8888hihhhhhkhhhhhgigkgkgkglglglglglnmjigigigigigmimimimiliok9898989898ffi9khhi8i8iejdldmimimifmiohohohvskdkdkdjejejejejejklelhlhlhlhlhlhrnkgkjgjgjgfcckft88aeegfgarC99npffffffttttffikfmmll',reg30:'8afkjsl9ccgladafjjjjjjjjjjbbmnmhplklljjnm9iljqnpjpljkmlsllkefeji9higiheii89i8qiiiidfeigohggfafm8ahkllahdpefmdpddnbb9ij7cbffqrrhllllllrljjjj9999nnpppppiommmmljihhhhhhrghhhh8888iiiiiiilhiiiigiglhlhlhlglglglglonkjhjhjhjhjhninininimipk9898989898ffi9liij8j8jekelenininifnipipipiwtldldldjfjfjfjfkekkmemimimimimimisolglkgkgkgfddkfu99affgggarD99oqffffffuuuuffilfnnmm',reg32:'9agmltnaddhmaeagkkkkkkkkkkbcnpnirnlnnkkpnajnksorlqmllnmunmlfgfkjaikhkifkj9aj9sjjkkegfjhpihhgbgn9aimmmbieregnereepccajk8dcggstsinnnnnntnkkkkaaaaoorrrrrjqnnnnmlkiiiiiithiiii9999jjjjjjjmjjjjjhkhninininhnhnhnhnpolkikikikikipkpkpkpknjrma9a9a9a9a9ggjanjjk9k9kflfnfojojojgojrjrjrjyvmememelglglglglflmnfnjnjnjnjnjnjupmhmlhlhlhgeemgw99bggihhbtFaaqrggggggwwwwggjmgopnn',reg34:'abhnmvoaeeiobfbhmmmmmmmmmmcdpqpktonoommqpalomuqsmsnmnpowonmghglkajliljgllabkaulkllfhgkirjijhchoabjnoncjftfhpftfeqddakm8ddhhuvukoooooovommmmaaaaqqssssslrppppnmljjjjjjvijjjjaaaaklkkkkkokkkkkiliojojojoioioioiorqnmjmjmjmjmjqlqlqlqlplsnaaaaaaaaaahhlbokkmamalgngogqlqlqlhqlskskskAxnfnfnfmhmhmhmhngnnpgpkpkpkpkpkpkwrninmjmjmjhffnhyaabhhjiicvIaasthhhhhhyyyyhhlohqqoo',reg35:'abiomwpbeeiobfbhmmmmmmmmmmcdprpktpnppmmrqblpmvqtntonnqoxponhhhmlajmjmkgmlablaullmmfhhljrjjjicipabkopockfughqfuffrddblm9edhhuvvkppppppwpmmmmbbbbrqtttttlsqqqqonljjjjjjwjkkkkaaaallllllloklllljljpjpjpjpjpjpjpjpsrnmkmkmkmkmkrmrmrmrmqltobababababaiilbpllmamamgngpgqlqlqliqltltltlByofofofnhnhnhnhnhnoqhqlqlqlqlqlqlxrojonjnjnjiffoizaachhjijcwJbbsuiiiiiizzzziiloiqrpp',reg36:'abionxqbffjpbfbinnnnnnnnnnddqsqlupoqpnnsqbmpnwrunupnoqpyqpohihnmbkmjmkhmmablavmmmmgihmjskkkidiqabloppdkgugiqfugfseebln9eeiivwwlppppppxqnnnnbbbbsruuuuumtqqqqpnmkkkkkkxjkkkkaaaammmmmmmplmmmmkmkpkpkpkqjqjqjqjptsonknknknknksmsmsmsmqmuobababababaiimbpllnananhohqhrmrmrmirmumumumCzpgpgpgninininiohopqhqmqmqmqmqmqmyspkpokokokiffoiAaaciikjkcxLbbtviiiiiiAAAAiimpirsqq',reg37:'acjpoyqbffjqcgcioooooooooodersrlvqpqqnotrbmqnxsvovqoprqzqpoiiinmbknknlhnnabmawnmnngiimktlkkjdjraclpqpdlgvhirgvggseebmo9feiiwxxlqqqqqqyqnnnnbbbbssvvvvvnurrrrponkkkkkkykllllaaaamnmmmmmqlmmmmknkqkqkqkqkqkqkqkqtspnlnlnlnlnltntntntnrnvpbababababajjmbqmmnananhphqhsnsnsnjsnvmvmvmDAqgqgqgoioioioipipprirmrmrmrmrmrmztpkpokokokjggpjBbbciikjkdyMbbuwjjjjjjBBBBjjnqjssrr',reg38:'bcjqozrbggkrcgcjoooooooooodestsmwrprrootsbnroxtwpvqppsqArqpijionblnlnminnbcmbxnnnnhjinkullljdjrbcmqrqdlhwhjsgwhgteebmo9feijxyymrrrrrrzroooobbbbttwwwwwnvssssqpnllllllzlmmmmbbbbnnnnnnnrmnnnnlnlrlrlrlrlrlrlrlrutpomomomomomtntntntnsnwqbbbbbbbbbbjjncrmmoboboiphritntntnjtnwnwnwnEBqhqhqhpjpjpjpjpipqsisnsnsnsnsnsnAuqlqplplpljggqjCbbdjjlkldzNccvxjjjjjjCCCCjjnrjttrr',reg40:'bdkrqBscgglsdhdkqqqqqqqqqqeftvtnysrtspqvtcospzuxqxsqrtsBsrqjkjpocmpmpnjpobcobzoopphkjomvmmmkektbdnrsreniyikthyihvffcnpagfjkzAAnssssssAtppppccccvuxxxxxowttttrqommmmmmAmnnnnbbbbooooooosnoooompmsmsmsmtmtmtmtmswvrpnpnpnpnpnvpvpvpvptoxrcbcbcbcbcbkkocsoopbpbpjrisiuououokuoxoxoxoHDshshshqkqkqkqkrjrrtjtotototototoBvrmrqmqmqmkhhrkEbbdkkmlmeBQccwykkkkkkEEEEkkoskuvtt',reg43:'cemtsEvdiinueielssssssssssfgvxvpAutvursxvdqurCwAsAustwuEvuslllrqdoqnqokqqcdpcBqqqqjllqnyonnmfmvceptuufojAjlwiAjixggdprbhgllBDCpuuuuuuDvrrrrddddxwAAAAAqzwwwwusqooooooDnooooccccqqqqqqqupqqqqnqnuououovnvnvnvnuyxtrororororoxqxqxqxqvqAtdcdcdcdcdcmmqdupprcrcrktkvkwqwqwqmwqAqAqAqKGujujujslslslsltlttvkwqwqwqwqwqwqEyunusnsnsnmiitmHccellomnfDUddzBmmmmmmHHHHmmqumwxvv',reg45:'denvtFweiiovejemttttttttttghxzxqCwuwwstzxerwsEyCtBvtuxvGwvummmsrdpsosplsrderdDrrsskmmrozpopngnwdequwvgpkCkmxjCkjzhheqtbihmmDEEqwwwwwwFwsssseeeeyyCCCCCrAxxxxvtrppppppFoppppddddrrrrrrrvqrrrrosowpwpwpwowowowowAyuspspspspspzszszszsxrCuededededednnrewrrsdsdslulwlyryryrnyrCrCrCrMIvkvkvktmtmtmtmumuvxlxrxrxrxrxrxrGzvovupupupnjjvnJddfmmpnofFWeeADnnnnnnJJJJnnrvnyzww',reg48:'dfpxvIyekkpyflfovvvvvvvvvvhizBzsEywyyuvBzftyuGAEvExvwzxJyxvnonuteruqurmutdfsdGttuulontqCrqqphpydfrwyxhrlFmozlFlkBiiesvcjinoGHHsyyyyyyIyuuuuffffBAEEEEEtDzzzzxvtrrrrrrIqrrrrddddtttttttysttttqtqyryryryqyqyqyqyCBwurururururBuBuBuBuztExfdfdfdfdfdootfyssududumwmymAtAtAtoAtEtEtEtPLxlxlxlvovovovownwxznztztztztztztJCxqxvqvqvqollxoMeegooqpqhI~ffDFooooooMMMMootyoAByy',reg51:'egqzxLAfllrAgmgpxxxxxxxxxxijBDBtHAyAAwxEBfvAwJCHxGzxyBAMAzxopowvfsvsvtovvegueIvvvvmpovrEsssqiqBegtyAzitmHnpBmHmmDjjfuwdkjppIKJtAAAAAAKAwwwwffffDCHHHHHvFBBBBzxvssssssKstttteeeevvvvvvvAtvvvvsvsAsAsAsAsAsAsAsAFDywtwtwtwtwtEvEvEvEvBvHzfefefefefeqqvgAuuwewewoynAoCvCvCvqCvHvHvHvSOzmzmzmxpxpxpxpyoyzBoBvBvBvBvBvBvMEzszxsxsxsqmmzqPeehppsqsiL~ggFIqqqqqqPPPPqqvAqCDBB'};
var INKT={hint22:\['acbbbbbcbbbcbccbbcccacbcbbdcbcccbbcbcccbccbccccbcbcbbcbbbbccbcbabbcbbbbbccaccccbcbcbbbbbbbcbdcbacbcbbdbcbcbbcbbbcbbbcbcbbccbbbbbbbbbbbbccccacaabcbbbbbbbccccbccbbbbbbbbbbbbac9abcbbbbbcbbbbbbcbbbbbbbbbbbbbbbcbbbcbcbcbcbcbbbbbbbbbccbb99aaa9aaccccbacccccccccccbbccccccbccbbbbbbbbcccccabbbbbbbbbbbbbbcbcbcbcbcbcbbbbbbcccccccaccaabcbbcbbcddbbcbbddedcdcccdccbcbcccc','afholrpehhkofieknjmmnmnmnnffnonmrnmmollnnfkmlqnpnqmlnnosmnmikimmekmjllkllefkeqllmljkjllqklkjfkoafkmnnfkirmonirjiphhflmehfmorrrmnnnnnnqmllllehhhpnpppppmpnnnnnnmkkkkkksjlllleghhlllllllomlllllmlnknkqmmjmjmjmjoqpollllllllllnlnlnlnlnlqnihhhhhggfeqlmimkklhleljlinjnlnlnlnnlplplplrtmjmjmilklklklknjnlnjnlnlnlnlnlnnsqnlnmkmkmkifikkveffijjllhtwggnrsntnunvvtuuumosoopp'],hint24:\['adcbbbbccbbccccbbdccacbcbbdcccccbbcbcccbcdbccccbcbcbbcbbbbcdbcbabbcbbbbbcdacdccbcbcbbcbbbbcbdcbadbcbbdbcbccbcbcbcbbbcbcbbccbbbbbbbbbbbbccccad9abcbbbbbbbccccbccbbbbbbbbbbbbad9abcbbbbbcbccccbcbbbbbbbbbbbbbbbcbbbcbcbcbcbcbbbbbbbbbccbb99aa99aaddddbaccccdcccdcdbbccccccbccbbbbbbbbcccccabbbbbbbbbbbbcbccccccccccccbbbbbccccccdaccaabccbcbccddbccbcddedcdccceccbcbcccc','afipmtqehhlqfjfkoknnononooggoqontpnnpmmpoflnmspqornmoopunonjljooflnkmmkmmfglfrmmnmjlkmmslmlkflpafknoofljtnpojtkiqiifmnfignqtttnpppppprnmmmmehhhrpqqqqqnqoooooonllllllukmmmmfhhhmmmmmmmqnmmmmmnmplplrnnknknknkprrpmmmmmmmmmmpmpmpmpmomsoiiiiiihhffrmnjnllmhmfmkmjokpmpmpmopmqmqmqmsvnjnjnjmlmkmlmkokomokomomomomomoousomonlnlnljgjllxfffjkjmmivyghotuovowowwuwwwnqtqqqq'],hint29:\['adcbcbcccbccccdbbdccadccbbeccddcbbcbcccbcdbccccbcbccccbbcbcdccbabbcbbbcbcdacdccbcbccbcbbcbccedcadbccbeccbdcccbcbdbbbcbdcbddbbbcbbbbbbbbccccad9bbcbbbbbbbccccbccbbbbbbbbbbbbad9abcbbbbbcbccccbcbbbbbbbbbbbbbbbcbbbcbcbcbcbcbbbbbbbbbccbb99a999abddddb9ccccdcccdcdbbccccccbccbbbbbbbbcccccacccccccccbcbccccccccccccccbbbbbccccccdaccaabccbccccedbcdcceeeededcdeccbcbdddd','agkspxufjjntglgnrmpqqqrqrqhhrtsqxsqqsppsrgnqpvsuqvqorrsyqrqlnkqqgoqmponopghogvoppplnmoovnonmgnsagnqrrgnlxqsrlxmktkkgoqgkhqtxxxqssssssvqppppfjjjusuuuuupurrrrrqqooooooymoooofjjjpoppppptpooooopososouqqmqmqmqmsvuspopopopopososososorpwrkkkjkkiiggvoqkqoopjpgpmplrmsososorsoupupupwzqlqlqlononononrmrornrorororororryvrorqnqnqnlhlooBggglmlopkADijrxzrzrArBBzABBptxtttt'],hint32:\['aecccbcccccdcddbbdddadccbbedcdddbbdbdddbdebddddbdbdcccbbcbcecdcabccbbbcbceaceccbcbccccbccbccedcaebccbecdbdccdbcbdccbcbdccddbbccbbbbbbbbddddae9bbdbbbbbbbccccbdccccccccbbbbbae9abcbbbbbdbccccbcbbcbcbcbbbbbbbbdbbbdbdbdbdbdbbbbbbbbbdcbb999999bbeeeeb9dccdedcdedebbdcdcdcbdcbbbbbbbbdcdcdaccccccccccccccccccccccccccbcbbbccccccdaddaacccbcccceebcdcceefededddfccbdbdddd','ahluqzwfkkpvhmgosnrrsrsssshisvtszusruqquthpsrytwsxsqstuAstrmolsshproqpoqqgipgxqrrqnooqqxpqpohouahortthpmzrusmznlvllhqsglirvzzzruuuuuuxrqqqqgkkkwtwwwwwrwtttttssppppppAoppppgkkjrqrrrrrvrqqqqqrqupupxsrorororouxwuqpqpqpqpqpuquququqtqyslllklljjhgxqslspprkrgrnrmtntqtqtqttqwrwrwryCsnsnsmqoqoqoqososqtotqtqtqtqtqttAxtqtrprprpmimppEghhmnmqqlCGjjtzBtCtDtEEBDEErvAvvvv']};
var ART={},ARTP={},ARTN=0,ARTDONE=0,ARTURLS=new Array(),ARTOK=false,FONTOK=false,ARTCB=null;
var FAM={reg:'GReg',bold:'GBold',hint:'GHint'};
var K4=4/3;
var G={s:1,ss:1,set:'1080',rw:1920,rh:1080,W:1920,H:1080,FW:1920,FH:1080,dx:0,dy:0,px0:0,py0:0,t:1,menu:0};
var NAVY='#26346e',WHITE='#ffffff',SOFT='#5a6aa6',INK='#1b2550',PALE='#d6e6ff';
var MC=document.createElement('canvas').getContext('2d');
var FMC={},INKC={};
function topic(p){ if(window.BYOND) BYOND.topic(p); }
function wsc(ctl,p){ if(window.BYOND) BYOND.winset(ctl,p); }
function dec(v){ try{ return decodeURIComponent(String(v).split('+').join(' ')); }catch(e){ return String(v); } }
function pyround(v){ var f=Math.floor(v), d=v-f; if(d>0.5) return f+1; if(d<0.5) return f; return (f%2===0)?f:f+1; }
function ptrunc(v){ return (v<0)?Math.ceil(v):Math.floor(v); }
function fdiv(a,b){ return Math.floor(a/b); }
function artStd(s){ s=s.split('-').join('+').split('_').join('/'); while(s.length%4) s+='='; return s; }
function artStart(n){ var i; for(i=0;i<ARTURLS.length;i++) URL.revokeObjectURL(ARTURLS\[i]); ARTURLS=new Array(); ART={}; ARTP={}; ARTN=+n; ARTDONE=0; ARTOK=false; FONTOK=false; if(ARTN===0){ ARTOK=true; FONTOK=true; artFire(); } }
function artBegin(id){ ARTP\[id]=new Array(); }
function artAdd(id,s){ if(!ARTP\[id]) ARTP\[id]=new Array(); ARTP\[id].push(s); }
function artBytes(id){ var b=atob(artStd(ARTP\[id].join(''))), n=b.length, u=new Uint8Array(n), i; for(i=0;i<n;i++) u\[i]=b.charCodeAt(i); delete ARTP\[id]; return u; }
function artEnd(id){
 var u=artBytes(id);
 if(id.indexOf('font_')===0){
  var role=id.substring(5), ff=new FontFace(FAM\[role]||role,u.buffer,{style:'normal',weight:'400'});
  ff.load().then(function(f){ document.fonts.add(f); ARTDONE++; artFire(); },function(){ ARTDONE++; artFire(); });
  return;
 }
 var url=URL.createObjectURL(new Blob(\[u],{type:'image/png'})), im=new Image();
 ARTURLS.push(url); im.src=url;
 im.decode().then(function(){ ART\[id]={url:url,im:im,w:im.naturalWidth,h:im.naturalHeight}; ARTDONE++; artFire(); },function(){ ARTDONE++; artFire(); });
}
function artDone(){ artFire(); }
function artFire(){ if(ARTDONE<ARTN) return; ARTOK=true; FONTOK=true; FMC={}; INKC={}; PREM={}; NINEC={}; if(ARTCB) ARTCB(); }
function setGeo(g){ var k; for(k in g) G\[k]=g\[k]; G.ss=(G.set==='1440')?K4:1; }
function sz(v){ return (G.set==='1440')?Math.round(v*K4):v; }
function fxa(x){ return Math.round(pyround(x+G.dx)*G.ss); }
function fya(y){ return Math.round(pyround(y+G.dy)*G.ss); }
function fpx(px){ return Math.max(1,Math.round(px*G.ss)); }
function fm(role,size){
 var k=role+size; if(FMC\[k]) return FMC\[k];
 MC.font=size+'px '+FAM\[role]; var m=MC.measureText('H');
 FMC\[k]={asc:m.fontBoundingBoxAscent,desc:m.fontBoundingBoxDescent,ca:m.actualBoundingBoxAscent,cd:m.actualBoundingBoxDescent};
 return FMC\[k];
}
var CHI=null;
function chIndex(){ if(CHI) return CHI; CHI={}; var i; for(i=0;i<MET_CH.length;i++) CHI\[MET_CH\[i]]=i; return CHI; }
function b62(c){ var k=c.charCodeAt(0); if(k>=48&&k<=57) return k-48; if(k>=97&&k<=122) return k-87; return k-29; }
function advOf(role,size,code){ var t=ADV\[role+size], i=chIndex()\[code]; if(t!==undefined&&i!==undefined&&t.charAt(i)!=='~') return b62(t.charAt(i)); MC.font=size+'px '+FAM\[role]; return MC.measureText(String.fromCharCode(code)).width; }
function twf(t,role,px,track){
 var size=fpx(px), w=0, i; t=String(t);
 for(i=0;i<t.length;i++) w+=advOf(role,size,t.charCodeAt(i));
 if(track) w+=track*G.ss*Math.max(0,t.length-1);
 return w;
}
function twb(t,role,px,track){ var size=fpx(px); MC.font=size+'px '+FAM\[role]; t=String(t); return MC.measureText(t).width+(track?track*G.ss*Math.max(0,t.length-1):0); }
function width(t,role,px,track){ return twf(t,role,px,track)/G.ss; }
function inkf(t,role,px){
 var size=fpx(px), k=role+size+'|'+t; if(INKC\[k]) return INKC\[k];
 var tb=INKT\[role+size], ci=chIndex(), n=t.length, i, ok=!!tb&&n>0, a=0;
 for(i=0;ok&&i<n;i++){ if(ci\[t.charCodeAt(i)]===undefined) ok=false; }
 if(ok&&(tb\[0].charAt(ci\[t.charCodeAt(0)])==='~'||tb\[1].charAt(ci\[t.charCodeAt(n-1)])==='~')) ok=false;
 if(ok){ for(i=0;i<n-1;i++) a+=advOf(role,size,t.charCodeAt(i)); INKC\[k]=\[b62(tb\[0].charAt(ci\[t.charCodeAt(0)]))-10,a+b62(tb\[1].charAt(ci\[t.charCodeAt(n-1)]))-10]; return INKC\[k]; }
 var pad=12, c=document.createElement('canvas'), x;
 MC.font=size+'px '+FAM\[role];
 c.width=Math.ceil(MC.measureText(t).width)+2*pad+12; c.height=size*2+2*pad;
 x=c.getContext('2d'); x.font=size+'px '+FAM\[role]; x.textBaseline='top'; x.fillStyle='#fff'; x.fillText(t,pad,pad);
 var d=x.getImageData(0,0,c.width,c.height).data, w=c.width, h=c.height, x0=-1, x1=-1, j;
 for(i=0;i<w;i++){ for(j=0;j<h;j++){ if(d\[(j*w+i)*4+3]>=100){ if(x0<0) x0=i; x1=i; break; } } }
 INKC\[k]=(x0<0)?\[0,0]:\[x0-pad,x1+1-pad];
 return INKC\[k];
}
function wrap(t,room,px,role){
 var lines=new Array(), cur='', words=String(t).split(' '), i, trial;
 for(i=0;i<words.length;i++){ trial=cur?(cur+' '+words\[i]):words\[i]; if(width(trial,role,px)>room&&cur){ lines.push(cur); cur=words\[i]; } else cur=trial; }
 if(cur) lines.push(cur);
 return lines;
}
function textLines(t,room,px,role){
 var out=new Array(), paras=String(t).split(String.fromCharCode(10)), i, j, w;
 for(i=0;i<paras.length;i++){ var p=paras\[i].trim(); if(!p){ out.push(''); continue; } w=wrap(p,room,px,role||'reg'); for(j=0;j<w.length;j++) out.push(w\[j]); }
 while(out.length&&!out\[out.length-1]) out.pop();
 return out;
}
function fitPx(t,role,px,room,floor){ while(px>floor&&width(t,role,px)>room) px-=2; return px; }
function el(tag,cls){ var d=document.createElement(tag); if(cls) d.className=cls; return d; }
function clear(n){ while(n.firstChild) n.removeChild(n.firstChild); }
function mkc(w,h){ var c=el('canvas','a'); c.width=Math.max(1,w); c.height=Math.max(1,h); return c; }
function raw(n){ var a=ART\[n]; return a?a.im:null; }
function lo(n){ return LO\[n]||\[1,1]; }
function cvRaw(n){ var im=raw(n), c; if(!im) return mkc(1,1); c=mkc(im.naturalWidth,im.naturalHeight); c.getContext('2d').drawImage(im,0,0); return c; }
function halvesC(im,w){
 var sw=im.naturalWidth, sh=im.naturalHeight, lw=Math.floor(w/2), c=mkc(w,sh), x=c.getContext('2d');
 x.drawImage(im,0,0,lw,sh,0,0,lw,sh); x.drawImage(im,sw-(w-lw),0,w-lw,sh,lw,0,w-lw,sh);
 return c;
}
function fitC(n,wr){ var im=raw(n); if(!im) return mkc(1,1); if(wr===lo(n)\[0]) return cvRaw(n); return halvesC(im,sz(wr)); }
function longerC(n,wr,a,b){
 var im=raw(n); if(!im) return mkc(1,1);
 if(wr<=lo(n)\[0]) return fitC(n,wr);
 var w=sz(wr), aa=sz(a), bb=sz(b), sw=im.naturalWidth, sh=im.naturalHeight, mid=Math.floor((aa+bb)/2), c=mkc(w,sh), x=c.getContext('2d'), i;
 x.drawImage(im,0,0,mid,sh,0,0,mid,sh);
 for(i=mid;i<mid+w-sw;i++) x.drawImage(im,mid,0,1,sh,i,0,1,sh);
 x.drawImage(im,mid,0,sw-mid,sh,mid+w-sw,0,sw-mid,sh);
 return c;
}
function tallC(n,hr,e){
 var im=raw(n); if(!im) return mkc(1,1);
 var th=sz(hr), ee=sz(e), sw=im.naturalWidth, sh=im.naturalHeight, cc=ee+Math.floor((sh-2*ee)/2), c=mkc(sw,th), x=c.getContext('2d'), i;
 x.drawImage(im,0,0,sw,cc,0,0,sw,cc);
 for(i=0;i<th-sh+1;i++) x.drawImage(im,0,cc,sw,1,0,cc+i,sw,1);
 x.drawImage(im,0,cc+1,sw,sh-cc-1,0,th-sh+cc+1,sw,sh-cc-1);
 return c;
}
function tintC(n,hex){
 var c=cvRaw(n), x=c.getContext('2d'), d=x.getImageData(0,0,c.width,c.height), a=d.data, r=parseInt(hex.substring(1,3),16), g=parseInt(hex.substring(3,5),16), b=parseInt(hex.substring(5,7),16), i, t;
 for(i=0;i<a.length;i+=4){ t=a\[i]*r+128; a\[i]=((t>>8)+t)>>8; t=a\[i+1]*g+128; a\[i+1]=((t>>8)+t)>>8; t=a\[i+2]*b+128; a\[i+2]=((t>>8)+t)>>8; }
 x.putImageData(d,0,0);
 return c;
}
function bicK(x){ var a=-0.5; x=Math.abs(x); if(x<1) return ((a+2)*x-(a+3))*x*x+1; if(x<2) return (((x-5)*x+8)*x-4)*a; return 0; }
function coeffs(inSize,outSize){
 var scale=inSize/outSize, fs=Math.max(scale,1), sup=2*fs, ss=1/fs, out=new Array(), xx, center, xmin, xmax, x, w, ww, k;
 for(xx=0;xx<outSize;xx++){
  center=(xx+0.5)*scale; ww=0; xmin=Math.trunc(center-sup+0.5); if(xmin<0) xmin=0; xmax=Math.trunc(center+sup+0.5); if(xmax>inSize) xmax=inSize; xmax-=xmin; k=new Array(xmax);
  for(x=0;x<xmax;x++){ w=bicK((x+xmin-center+0.5)*ss); k\[x]=w; ww+=w; }
  for(x=0;x<xmax;x++){ if(ww!==0) k\[x]/=ww; k\[x]=(k\[x]<0)?Math.trunc(k\[x]*4194304-0.5):Math.trunc(k\[x]*4194304+0.5); }
  out.push({m:xmin,k:k});
 }
 return out;
}
function clip8(v){ v=Math.floor(v/4194304); return (v<0)?0:((v>255)?255:v); }
function resampleH(src,sw,sh,dw){
 var cf=coeffs(sw,dw), out=new Uint8ClampedArray(dw*sh*4), y, x, i, c, s, o, k, m;
 for(y=0;y<sh;y++){ for(x=0;x<dw;x++){ k=cf\[x].k; m=cf\[x].m; for(c=0;c<4;c++){ s=2097152; for(i=0;i<k.length;i++) s+=src\[(y*sw+m+i)*4+c]*k\[i]; out\[(y*dw+x)*4+c]=clip8(s); } } }
 return out;
}
function resampleV(src,sw,sh,dh){
 var cf=coeffs(sh,dh), out=new Uint8ClampedArray(sw*dh*4), y, x, i, c, s, k, m;
 for(y=0;y<dh;y++){ k=cf\[y].k; m=cf\[y].m; for(x=0;x<sw;x++){ for(c=0;c<4;c++){ s=2097152; for(i=0;i<k.length;i++) s+=src\[((m+i)*sw+x)*4+c]*k\[i]; out\[(y*sw+x)*4+c]=clip8(s); } } }
 return out;
}
function uniform(a){ var i; for(i=4;i<a.length;i+=4){ if(a\[i]!==a\[0]||a\[i+1]!==a\[1]||a\[i+2]!==a\[2]||a\[i+3]!==a\[3]) return false; } return true; }
function pilStretch(a,sw,sh,dw,dh){
 if(sw===dw&&sh===dh) return a;
 if(uniform(a)){ var o=new Uint8ClampedArray(dw*dh*4), i; for(i=0;i<o.length;i+=4){ o\[i]=a\[0]; o\[i+1]=a\[1]; o\[i+2]=a\[2]; o\[i+3]=a\[3]; } return o; }
 var t=a, w=sw;
 if(dw!==sw){ t=resampleH(t,sw,sh,dw); w=dw; }
 if(dh!==sh) t=resampleV(t,w,sh,dh);
 return t;
}
function premul(d){ var o=new Uint8ClampedArray(d.length), i, a, t; for(i=0;i<d.length;i+=4){ a=d\[i+3]; t=d\[i]*a+128; o\[i]=((t>>8)+t)>>8; t=d\[i+1]*a+128; o\[i+1]=((t>>8)+t)>>8; t=d\[i+2]*a+128; o\[i+2]=((t>>8)+t)>>8; o\[i+3]=a; } return o; }
function unpremul(d){ var i, a; for(i=0;i<d.length;i+=4){ a=d\[i+3]; if(a!==255&&a!==0){ d\[i]=Math.min(255,Math.floor(255*d\[i]/a)); d\[i+1]=Math.min(255,Math.floor(255*d\[i+1]/a)); d\[i+2]=Math.min(255,Math.floor(255*d\[i+2]/a)); } } return d; }
var PREM={};
function premOf(n){ if(PREM\[n]) return PREM\[n]; var c=cvRaw(n); PREM\[n]={w:c.width,h:c.height,d:premul(c.getContext('2d').getImageData(0,0,c.width,c.height).data)}; return PREM\[n]; }
function cropA(src,sw,x0,y0,w,h){ var o=new Uint8ClampedArray(Math.max(0,w*h*4)), y; for(y=0;y<h;y++) o.set(src.subarray(((y0+y)*sw+x0)*4,((y0+y)*sw+x0+w)*4),y*w*4); return o; }
var NINEC={};
function nineD(n,wr,hr,l,t,r,b){
 var W=sz(wr), H=sz(hr), key=n+'|'+W+'|'+H+'|'+G.set, c=mkc(W,H);
 if(!ART\[n]) return c;
 if(!NINEC\[key]){
  var P=premOf(n), sw=P.w, sh=P.h, L=sz(l), T=sz(t), R=sz(r), B=sz(b), out=new Uint8ClampedArray(W*H*4), xs=\[\[0,L,0,L],\[L,sw-R,L,W-R],\[sw-R,sw,W-R,W]], ys=\[\[0,T,0,T],\[T,sh-B,T,H-B],\[sh-B,sh,H-B,H]], i, j, y, piece, pw, ph;
  for(i=0;i<3;i++){ for(j=0;j<3;j++){
   var sx0=xs\[i]\[0], sx1=xs\[i]\[1], dx0=xs\[i]\[2], dx1=xs\[i]\[3], sy0=ys\[j]\[0], sy1=ys\[j]\[1], dy0=ys\[j]\[2], dy1=ys\[j]\[3];
   pw=dx1-dx0; ph=dy1-dy0; if(pw<=0||ph<=0||sx1<=sx0||sy1<=sy0) continue;
   piece=pilStretch(cropA(P.d,sw,sx0,sy0,sx1-sx0,sy1-sy0),sx1-sx0,sy1-sy0,pw,ph);
   for(y=0;y<ph;y++) out.set(piece.subarray(y*pw*4,(y+1)*pw*4),((dy0+y)*W+dx0)*4);
  } }
  NINEC\[key]=unpremul(out);
 }
 var x=c.getContext('2d'), id=x.createImageData(W,H); id.data.set(NINEC\[key]); x.putImageData(id,0,0);
 return c;
}
function faceBox(c){
 var x=c.getContext('2d'), w=c.width, h=c.height, d=x.getImageData(0,0,w,h).data, cx=Math.floor(w/2), cy=Math.floor(h/2), f=\[d\[(cy*w+cx)*4],d\[(cy*w+cx)*4+1],d\[(cy*w+cx)*4+2]];
 function same(px,py){ var o=(py*w+px)*4; return Math.max(Math.abs(d\[o]-f\[0]),Math.abs(d\[o+1]-f\[1]),Math.abs(d\[o+2]-f\[2]))<=18; }
 var l=cx, r=cx, t=cy, b=cy;
 while(l-1>=0&&same(l-1,cy)) l--; while(r+1<w&&same(r+1,cy)) r++; while(t-1>=0&&same(cx,t-1)) t--; while(b+1<h&&same(cx,b+1)) b++;
 return \[l,t,r+1,b+1];
}
function Layer(host,ox,oy){ this.host=host; this.ox=ox; this.oy=oy; }
Layer.prototype.put=function(c,x,y){ c.style.left=(fxa(x)-this.ox)+'px'; c.style.top=(fya(y)-this.oy)+'px'; this.host.appendChild(c); return c; };
Layer.prototype.putF=function(c,xf,yf){ c.style.left=(xf-this.ox)+'px'; c.style.top=(yf-this.oy)+'px'; this.host.appendChild(c); return c; };
Layer.prototype.text=function(t,x,cy,px,role,color,align,w,track,stroke){
 t=String(t); role=role||'reg'; var size=fpx(px), tw=twb(t,role,px,track), x0=(x+G.dx)*G.ss;
 if(align==='center') x0+=w*G.ss/2-tw/2; else if(align==='right') x0+=w*G.ss-tw;
 var m=fm(role,size), base=(cy+G.dy)*G.ss+(m.ca-m.cd)/2, top=base-m.asc, sp, sk;
 function mk(){ var s=el('span','t'); s.textContent=t; s.style.font=size+'px '+FAM\[role]; s.style.lineHeight=(m.asc+m.desc)+'px'; s.style.left=(x0-this.ox)+'px'; s.style.top=(top-this.oy)+'px'; if(track) s.style.letterSpacing=(track*G.ss)+'px'; return s; }
 if(stroke){ sk=mk.call(this); sk.style.color=stroke; sk.style.webkitTextStroke=(2*Math.max(1,Math.round(2*G.ss)))+'px '+stroke; this.host.appendChild(sk); }
 sp=mk.call(this); sp.style.color=color||WHITE; this.host.appendChild(sp);
 if(sk){ sp.stroke=sk; }
 return sp;
};
function keyPiece(k){
 var g={Left:String.fromCharCode(8592),Right:String.fromCharCode(8594),Up:String.fromCharCode(8593),Down:String.fromCharCode(8595)};
 if(k==='Enter'||k==='Esc'||k==='Ctrl') return {n:'key_'+k.toLowerCase(),letter:null};
 return {n:'key_sq',letter:g\[k]||k};
}
var HF={band:'hintband',bandX:1271,bandY:1012,right:1896,cy:1033,kg:9,pg:32,sg:8,inset:2};
var LETTER_ROW={'1080':18.5,'1440':25.0};
function hintDraws(L,sdx,pairs,stroke){
 var sc=G.ss, kg=Math.round(HF.kg*sc), pg=Math.round(HF.pg*sc), sg=Math.round(HF.sg*sc), cur=Math.round((HF.right+sdx)*sc)-Math.round(HF.inset*sc), ops=new Array(), first=HF.right, p, i, j, parts, ink, right, placed, kp, gw, kx, lf, q;
 for(p=pairs.length-1;p>=0;p--){
  ink=inkf(pairs\[p]\[1],'hint',24); right=cur-(ink\[1]-ink\[0])-kg; placed=new Array(); parts=pairs\[p]\[0].split('+');
  for(j=parts.length-1;j>=0;j--){ kp=keyPiece(parts\[j]); gw=sz(lo(kp.n)\[0]); kx=pyround((right-gw)/sc-sdx); lf=(sc===1)?(kx+sdx):Math.round((kx+sdx)*sc); placed.push({kp:kp,kx:kx,lf:lf,gw:gw}); right=lf-sg; }
  q=placed\[0]; ops.push({k:'text',t:pairs\[p]\[1],x:(q.lf+q.gw+kg-ink\[0])/sc-sdx});
  for(i=0;i<placed.length;i++) ops.push({k:'key',kp:placed\[i].kp,x:placed\[i].kx,lf:placed\[i].lf,gw:placed\[i].gw});
  q=placed\[placed.length-1]; cur=q.lf-pg; first=q.kx;
 }
 return {ops:ops,first:first};
}
function drawHints(L,sdx,sdy,pairs,stroke){
 var r=hintDraws(L,sdx,pairs,stroke), i, o, ox=G.dx, oy=G.dy, kh, c, sp, out=new Array();
 G.dx=sdx; G.dy=sdy;
 for(i=0;i<r.ops.length;i++){
  o=r.ops\[i];
  if(o.k==='text'){ sp=L.text(o.t,o.x,HF.cy,24,'hint',WHITE,'left',0,0,stroke); out.push(sp); if(sp.stroke) out.push(sp.stroke); continue; }
  kh=lo(o.kp.n)\[1]; c=L.put(cvRaw(o.kp.n),o.x,HF.cy-Math.floor(kh/2)); out.push(c);
  if(o.kp.letter){ var tf=fya(HF.cy-Math.floor(kh/2)), mid=o.lf+o.gw/2, size=fpx(22), m=fm('hint',size), ink=inkf(o.kp.letter,'hint',22), s2=el('span','t'); s2.textContent=o.kp.letter; s2.style.font=size+'px '+FAM.hint; s2.style.color='#091538'; s2.style.lineHeight=(m.asc+m.desc)+'px'; s2.style.left=(mid-(ink\[0]+ink\[1])/2-L.ox)+'px'; s2.style.top=(tf+LETTER_ROW\[G.set]+(m.ca-m.cd)/2-m.asc-L.oy)+'px'; L.host.appendChild(s2); out.push(s2); }
 }
 G.dx=ox; G.dy=oy;
 return {els:out,first:r.first};
}
function animateEl(e,frames,ms,ease,delay){ try{ return e.animate(frames,{duration:ms,easing:ease||'linear',delay:delay||0,fill:'both'}); }catch(err){ return null; } }
var EASE={cubicOut:'cubic-bezier(0.215,0.61,0.355,1)',quadIn:'cubic-bezier(0.55,0.085,0.68,0.53)',quadOut:'cubic-bezier(0.25,0.46,0.45,0.94)',backOut:'cubic-bezier(0.175,0.885,0.32,1.275)',sine:'cubic-bezier(0.445,0.05,0.55,0.95)',lin:'linear'};

var CTL='mapwindow.promptoverlay';
var POP={sr:10,sb:9,head:60,w:899,max:1403,step:6,headCy:30,btnW:291,btnGap:75,btnH:74,btnEnd:116,padTop:40,padBottom:56,padSide:56,linePitch:32,nameFloor:24,body:24,centerLines:3,namePitch:46,nameWrap:34,msgMax:10,longPx:20,longPitch:30,longCol:760,gapNameMsg:12,gapToBody:24,gapToButtons:36,stackGap:20};
var PLAY={head:20,aboveGap:48,aboveTop:40,clearTop:40,clearBottom:110,keysGap:14,hudRow:146,hudGap:12,keysH:36,plate:\[14,17,752,234],party:\[26,412,352,733],plateGap:24};
var PICK={vis:8,inset:30,filterAt:8,rowH:60,pitch:64,textX:26,scrollGap:28,scrollW:8};
var PILL={crop:\[186,22,689,75],shape:\[188,24,686,72],plain:\[40,460],textX:26,h:53};
var ROWMAX=569, ROWPLAIN=\[11,565], BRKPLAIN=\[32,571];
var AREA={pad:\[24,18],lines:7,slice:\[27,18,30,38]};
var COLOR={pitch:\[66,57],spec:\[300,240],frame:\[18,16,26],barW:34,recentGap:36,cap:34,gap:64};
var PRESETS=\['#ff8080','#ffff80','#80ff80','#00ff80','#80ffff','#0080ff','#ff80c0','#ff80ff','#ff0000','#ffff00','#80ff00','#00ff40','#00ffff','#0080c0','#8080c0','#ff00ff','#804040','#ff8040','#00ff00','#008080','#004080','#8080ff','#800040','#ff0080','#800000','#ff8000','#008000','#008040','#0000ff','#0000a0','#800080','#8000ff','#400000','#804000','#004000','#004040','#000080','#000040','#400040','#400080','#000000','#808000','#808040','#808080','#408080','#c0c0c0','#400040','#ffffff'];
var WORDS={text:'Text',password:'Password',num:'Number',uint:'Number',message:'Message',pick:'Choose',confirm:'Confirm',color:'Color'};
var NEGW=\['no','cancel','deny','refuse','decline','keep','back','nevermind','never mind','abort','not now','exit','leave','close'];
var root=document.getElementById('root');
var S={seq:0,mode:'text',nul:0,title:'',msg:'',init:'',btns:\[],labels:\[],lower:\[],vis:\[],sel:-1,first:0,filt:'',visRows:8,cur:0,stack:false,keys:true,box:null,busy:true,showing:false,recent:\[],mw:0,mh:0,lines:7};
var PEND=null, LIVE=false, CUR={pop:null,ctl:null,parts:{}}, GHOST=null, CLOSING=null, DRAG=null, PAN={x:0,y:0}, MSGLINES=7;
function visW(w){ return w-POP.sr; }
function visH(h){ return h-POP.sb; }
function isNeg(t){ var l=String(t).toLowerCase().trim(), i, w; if(l==='hell no') return true; for(i=0;i<NEGW.length;i++){ w=NEGW\[i]; if(l===w||l.indexOf(w+' ')===0||l.indexOf(w+',')===0||l.indexOf(w+'.')===0||l.indexOf(w+'!')===0) return true; } return false; }
function escIdx(){ var n=S.btns.length, i; if(n===1) return 0; for(i=n-1;i>=0;i--){ if(isNeg(S.btns\[i])) return i; } return -1; }
function btnSpan(n){ return n*POP.btnW+(n-1)*POP.btnGap; }
function btnXs(cx,n){ var x0=cx-fdiv(btnSpan(n),2), o=new Array(), i; for(i=0;i<n;i++) o.push(x0+i*(POP.btnW+POP.btnGap)); return o; }
function rowFits(n){ return btnSpan(n)+2*POP.btnEnd+POP.sr<=POP.w; }
function promptWidth(title,body,labels,w){
 if(w) return w;
 var need=btnSpan(labels.length)+2*(POP.btnEnd-POP.padSide);
 if(body) need=Math.max(need,body.need);
 if(title) need=Math.max(need,Math.min(width(title,'bold',POP.nameFloor),POP.max));
 w=Math.max(POP.w,Math.min(POP.max,need+2*POP.padSide+POP.sr));
 return (w>POP.w)?(POP.w+Math.ceil((w-POP.w)/POP.step)*POP.step):w;
}
function nameFit(t,room){ var px=fitPx(t,'bold',38,room,POP.nameFloor); if(width(t,'bold',px)<=room) return {px:px,lines:\[t]}; return {px:POP.nameFloor,lines:wrap(t,room,POP.nameFloor,'bold')}; }
function promptLayout(pw,title,message,body,labels){
 var fw=visW(pw), base=fw-2*POP.padSide, ops=new Array(), yy=POP.head+POP.padTop, i, nf, pitch, plain, left, top, col, xoff, ll, ml;
 if(title){ nf=nameFit(title,base); pitch=(nf.lines.length===1)?POP.namePitch:POP.nameWrap; for(i=0;i<nf.lines.length;i++){ ops.push({k:'name',t:nf.lines\[i],y:yy+fdiv(pitch,2),px:nf.px}); yy+=pitch; } if(nf.lines.length>1) yy+=POP.namePitch-POP.nameWrap; }
 if(message){
  if(title) yy+=POP.gapNameMsg;
  plain=textLines(message,base,POP.body); left=plain.length>POP.centerLines; top=yy;
  if(left){ col=Math.min(base,POP.longCol); xoff=POP.padSide+fdiv(base-col,2); ll=textLines(message,col,POP.longPx); for(i=0;i<Math.min(ll.length,POP.msgMax);i++){ ops.push({k:'col',t:ll\[i],x:xoff,y:yy+fdiv(POP.longPitch,2),px:POP.longPx}); yy+=POP.longPitch; } if(ll.length>POP.msgMax) ops.push({k:'msgscroll',top:top,h:POP.msgMax*POP.longPitch,frac:POP.msgMax/ll.length,all:ll,pitch:POP.longPitch,px:POP.longPx,x:xoff}); }
  else { ml=plain; for(i=0;i<Math.min(ml.length,POP.msgMax);i++){ ops.push({k:'line',t:ml\[i],y:yy+fdiv(POP.linePitch,2),px:POP.body}); yy+=POP.linePitch; } }
 }
 if(body){ if(title||message) yy+=POP.gapToBody; ops.push({k:'body',y:yy}); yy+=body.h; }
 yy+=POP.gapToButtons; ops.push({k:'buttons',y:yy}); yy+=POP.btnH+POP.padBottom+POP.sb;
 return {ops:ops,h:yy};
}
function promptPlan(title,message,body,labels,w){ var pw=promptWidth(title,body,labels,w), l=promptLayout(pw,title,message,body,labels); return {w:pw,h:l.h,ops:l.ops}; }
function crossesParty(vw){ return G.rw/2-vw/2<PLAY.party\[2]+PLAY.plateGap; }
function plateCross(l,vw){ return l<PLAY.plate\[2]&&PLAY.plate\[0]<l+vw; }
function plateOverlap(left,top,vw,vh){ var t=top+G.dy; return plateCross(left+G.dx,vw)&&t<PLAY.plate\[3]&&PLAY.plate\[1]<t+vh; }
function playBottom(keys){ return keys?(PLAY.hudRow+PLAY.hudGap+PLAY.keysH+PLAY.keysGap):(PLAY.hudRow+PLAY.hudGap); }
function playRoom(keys){ return G.rh-playBottom(keys)-PLAY.clearTop; }
function abovePlayer(w,h,keys){
 var headFinal=fdiv(G.FH,2)-PLAY.head, headRef=headFinal/G.ss-G.dy, vw=visW(w), vh=visH(h), under=keys?(PLAY.keysH+PLAY.keysGap):0;
 var top=ptrunc(headRef-PLAY.aboveGap-under-vh), left=ptrunc(fdiv(G.rw,2)-G.dx-fdiv(vw,2));
 if(top+G.dy>=PLAY.aboveTop&&!plateOverlap(left,top,vw,vh)) return \[left,top];
 var mid=ptrunc(fdiv(G.rh,2)-G.dy-fdiv(vh,2)), low=ptrunc(G.rh-playBottom(keys)-G.dy-vh), hi=ptrunc(PLAY.clearTop-G.dy), floor;
 if(plateCross(left+G.dx,vw)){ floor=ptrunc(PLAY.plate\[3]+PLAY.plateGap-G.dy); if(floor<=low) hi=Math.max(hi,floor); }
 return \[left,Math.min(Math.max(hi,mid),low)];
}
function centered(w,h){ return \[960-fdiv(visW(w),2),540-fdiv(visH(h),2)]; }
function Block(h,need,draw){ this.h=h; this.need=need; this.draw=draw; }
function rowC(w,state){ var n=(state==='on')?'row_on':'row_idle'; if(w<=ROWMAX) return fitC(n,w); return longerC(n,w,ROWPLAIN\[0],ROWPLAIN\[1]); }
function brkC(w){ if(w+35<=lo('row_brk')\[0]&&w<=ROWMAX) return fitC('row_brk',w+35); return longerC('row_brk',w+35,BRKPLAIN\[0],BRKPLAIN\[1]); }
function scrollbar(L,x,y,h,start,size){
 var tr=tallC('scr_track',h,4), tl=L.put(tr,x,y), th=Math.max(lo('scr_thumb')\[1],pyround((h+4)*size)), ty=y-2+pyround((h+4-th)*start), bar=tallC('scr_thumb',th,6), lf=fxa(x)-Math.floor((bar.width-tr.width+1)/2);
 L.putF(bar,lf,fya(ty));
 return {track:tl,bar:bar,x:x,y:y,h:h};
}
function pillC(w){ return longerC('pill',w,PILL.plain\[0],PILL.plain\[1]); }
function focusCorners(L,x,y,w,h){ var o=new Array(); o.push(L.put(cvRaw('sel1'),x-9,y-9)); o.push(L.put(cvRaw('sel2'),x+w-23,y-9)); o.push(L.put(cvRaw('sel3'),x+w-23,y+h-23)); o.push(L.put(cvRaw('sel4'),x-9,y+h-23)); return o; }
function inputEl(cls,x,cy,w,px,role,color,align,pad){
 var size=fpx(px), m=fm(role,size), lh=Math.ceil(m.asc+m.desc), i=el((cls==='ta')?'textarea':'input','in '+cls);
 if(cls!=='ta'){ i.type='text'; }
 i.setAttribute('autocomplete','off'); i.setAttribute('spellcheck','false');
 i.style.font=size+'px '+FAM\[role]; i.style.color=color; i.style.caretColor=color; i.style.textAlign=align||'left';
 i.style.left=((x+G.dx)*G.ss-(pad||0))+'px'; i.style.width=(w*G.ss)+'px'; i.style.height=lh+'px'; i.style.lineHeight=lh+'px';
 var base=(cy+G.dy)*G.ss+(m.ca-m.cd)/2; i.style.top=(base-m.asc)+'px';
 return i;
}
function fieldText(kind,text,password){
 var tw=text?width(password?dots(text.length):text,'reg',POP.body):0;
 return new Block(PILL.h,Math.max(0,Math.floor(tw)+60),function(L,x,y,w){
  L.put(pillC(w),x,y);
  var ox=PILL.shape\[0]-PILL.crop\[0], oy=PILL.shape\[1]-PILL.crop\[1];
  CUR.parts.focus=focusCorners(L,x+ox,y+oy,w-2*ox,PILL.shape\[3]-PILL.shape\[1]);
  var inp=inputEl('fld',x+PILL.textX,y+fdiv(PILL.h,2),w-PILL.textX-30,POP.body,'reg',NAVY,'left',0);
  inp.style.left=(parseFloat(inp.style.left)-L.ox)+'px'; inp.style.top=(parseFloat(inp.style.top)-L.oy)+'px';
  if(password) inp.type='password';
  inp.maxLength=(kind==='color')?7:4096; inp.value=text||''; L.host.appendChild(inp); CUR.parts.input=inp;
 });
}
function dots(n){ var s='', i; for(i=0;i<n;i++) s+=String.fromCharCode(8226); return s; }
function fieldNumber(text){
 var bw=lo('band')\[0], bh=lo('band')\[1];
 return new Block(bh+100,0,function(L,x,y,w){
  var mid=x+fdiv(w,2), bwid=Math.min(bw,w), yy=y+50, up=lo('arr_up'), dn=lo('arr_dn');
  var a1=L.put(cvRaw('arr_up'),mid-fdiv(up\[0],2),y), band=L.put(fitC('band',bwid),mid-fdiv(bwid,2),yy), a2=L.put(cvRaw('arr_dn'),mid-fdiv(dn\[0],2),yy+bh+9);
  a1.className+=' hot arrow'; a2.className+=' hot arrow'; a1.setAttribute('data-step','1'); a2.setAttribute('data-step','-1');
  var inp=inputEl('fld',mid-200,yy+32,400,38,'bold',WHITE,'center',0);
  inp.style.left=(parseFloat(inp.style.left)-L.ox)+'px'; inp.style.top=(parseFloat(inp.style.top)-L.oy)+'px';
  inp.value=text||''; L.host.appendChild(inp); CUR.parts.input=inp; CUR.parts.up=a1; CUR.parts.dn=a2;
 });
}
function pickBody(visible){
 var n=S.labels.length, vis=Math.min(n,visible), scroll=n>vis, widest=0, i;
 for(i=0;i<n;i++){ var lw=S.lw\[i]; if(lw>widest) widest=lw; }
 var rowsW=Math.floor(widest)+2*PICK.textX+8, need=rowsW+(scroll?(PICK.scrollGap+PICK.scrollW):0)+2*PICK.inset, showF=n>PICK.filterAt, fh=showF?(PICK.rowH+12):0;
 var h=fh+Math.max(1,vis)*PICK.pitch-(PICK.pitch-PICK.rowH);
 return new Block(h,need,function(L,x,y,w){
  x+=PICK.inset; w-=2*PICK.inset;
  var rw=w-(scroll?(PICK.scrollGap+PICK.scrollW):0), yy=y;
  if(showF){
   L.put(pillC(w),x,yy+fdiv(PICK.rowH-PILL.h,2));
   var cy=yy+fdiv(PICK.rowH,2), inp=inputEl('fld flt',x+PICK.textX,cy,w-PICK.textX-30,POP.body,'reg',NAVY,'left',0);
   inp.style.left=(parseFloat(inp.style.left)-L.ox)+'px'; inp.style.top=(parseFloat(inp.style.top)-L.oy)+'px'; inp.placeholder='Type to filter'; L.host.appendChild(inp); CUR.parts.input=inp;
   yy+=fh;
  }
  CUR.parts.pick={L:L,x:x,y:yy,rw:rw,w:w,vis:vis,scroll:scroll,rows:new Array(),sb:null,none:null,brk:null,ptr:null};
  renderPick();
 });
}
function renderPick(){
 var P=CUR.parts.pick; if(!P) return; var L=P.L, i, idx, on, r, c, t, n=S.vis.length;
 for(i=0;i<P.rows.length;i++){ r=P.rows\[i]; if(r.c.parentNode) r.c.parentNode.removeChild(r.c); if(r.t.parentNode) r.t.parentNode.removeChild(r.t); if(r.h.parentNode) r.h.parentNode.removeChild(r.h); }
 P.rows=new Array();
 if(P.none&&P.none.parentNode) P.none.parentNode.removeChild(P.none); P.none=null;
 if(!n) P.none=L.text('No matches',P.x+PICK.textX,P.y+30,POP.body,'reg',SOFT);
 for(i=0;i<P.vis;i++){
  idx=S.first+i; if(idx>=n) break; on=(idx===S.sel);
  c=L.put(rowC(P.rw,on?'on':'idle'),P.x,P.y+i*PICK.pitch);
  t=L.text(S.labels\[S.vis\[idx]],P.x+PICK.textX,P.y+i*PICK.pitch+30,POP.body,'reg',on?WHITE:NAVY);
  var hb=el('div','hit row'); hb.style.left=(fxa(P.x)-L.ox)+'px'; hb.style.top=(fya(P.y+i*PICK.pitch)-L.oy)+'px'; hb.style.width=sz(P.rw)+'px'; hb.style.height=sz(PICK.rowH)+'px'; hb.setAttribute('data-r',String(idx)); L.host.appendChild(hb);
  P.rows.push({c:c,t:t,h:hb});
 }
 if(P.brk&&P.brk.parentNode) P.brk.parentNode.removeChild(P.brk); if(P.ptr&&P.ptr.parentNode) P.ptr.parentNode.removeChild(P.ptr); P.brk=null; P.ptr=null;
 if(S.sel>=S.first&&S.sel<S.first+P.vis&&S.sel<n){ var ry=P.y+(S.sel-S.first)*PICK.pitch; P.brk=L.put(brkC(P.rw),P.x-17,ry-17); P.ptr=L.put(cvRaw('pointer'),P.x-52,ry-29); }
 if(P.sb){ if(P.sb.track.parentNode) P.sb.track.parentNode.removeChild(P.sb.track); if(P.sb.bar.parentNode) P.sb.bar.parentNode.removeChild(P.sb.bar); P.sb=null; }
 if(P.scroll&&n>0) P.sb=scrollbar(L,P.x+P.rw+PICK.scrollGap,P.y,P.vis*PICK.pitch-(PICK.pitch-PICK.rowH),S.first/n,Math.min(1,P.vis/n));
 for(i=0;i<P.rows.length;i++){ P.rows\[i].c.style.pointerEvents='none'; }
}
function messageArea(text){
 var h=MSGLINES*POP.linePitch+2*AREA.pad\[1]+20;
 return new Block(h,Math.max(760,S.mw||0),function(L,x,y,w){
  var box=nineD('pill',w,h,26,26,26,26); L.put(box,x,y);
  CUR.parts.focus=focusCorners(L,x,y,w,h); CUR.parts.area={L:L,x:x,y:y,w:w,h:h,box:box};
  var ta=inputEl('ta',x+AREA.pad\[0],y+AREA.pad\[1]+4+fdiv(POP.linePitch,2),w-2*AREA.pad\[0]-14,POP.body,'reg',NAVY,'left',0);
  ta.style.left=(parseFloat(ta.style.left)-L.ox)+'px';
  var tt=fya(y+AREA.pad\[1]+4)-L.oy; ta.style.top=tt+'px'; ta.style.height=(sz(MSGLINES*POP.linePitch))+'px'; ta.style.lineHeight=sz(POP.linePitch)+'px';
  ta.maxLength=32768; ta.value=text||''; L.host.appendChild(ta); CUR.parts.input=ta;
 });
}
function hexRgb(h){ return \[parseInt(h.substring(1,3),16),parseInt(h.substring(3,5),16),parseInt(h.substring(5,7),16)]; }
function rgbHsv(r,g,b){ r/=255; g/=255; b/=255; var mx=Math.max(r,g,b), mn=Math.min(r,g,b), d=mx-mn, h=0; if(d>0){ if(mx===r) h=((g-b)/d)%6; else if(mx===g) h=(b-r)/d+2; else h=(r-g)/d+4; h/=6; if(h<0) h+=1; } return \[h,(mx>0)?d/mx:0,mx]; }
function hsvRgb(h,s,v){ var i=Math.floor(h*6), f=h*6-i, p=v*(1-s), q=v*(1-s*f), t=v*(1-s*(1-f)), r, g, b; i=((i%6)+6)%6; if(i===0){r=v;g=t;b=p;} else if(i===1){r=q;g=v;b=p;} else if(i===2){r=p;g=v;b=t;} else if(i===3){r=p;g=q;b=v;} else if(i===4){r=t;g=p;b=v;} else {r=v;g=p;b=q;} return \[pyround(r*255),pyround(g*255),pyround(b*255)]; }
function hx2(n){ var q=Math.max(0,Math.min(255,Math.round(n))).toString(16); return (q.length<2)?('0'+q):q; }
function rgbHex(c){ return '#'+hx2(c\[0])+hx2(c\[1])+hx2(c\[2]); }
function specC(w,h,val){
 var c=mkc(w,h), x=c.getContext('2d'), d=x.createImageData(w,h), a=d.data, i, j, hue=new Array(), o, sat;
 for(i=0;i<w;i++){ var hv=hsvF(i/w); hue.push(hv); }
 for(j=0;j<h;j++){ sat=1-j/Math.max(1,h-1); for(i=0;i<w;i++){ o=(j*w+i)*4; a\[o]=clampB(((1-sat)+sat*hue\[i]\[0])*val*255); a\[o+1]=clampB(((1-sat)+sat*hue\[i]\[1])*val*255); a\[o+2]=clampB(((1-sat)+sat*hue\[i]\[2])*val*255); a\[o+3]=255; } }
 x.putImageData(d,0,0); return c;
}
function hsvF(h){ var i=Math.floor(h*6), f=h*6-i, q=1-f, t=f; i=i%6; if(i===0) return \[1,t,0]; if(i===1) return \[q,1,0]; if(i===2) return \[0,1,t]; if(i===3) return \[0,q,1]; if(i===4) return \[t,0,1]; return \[1,0,q]; }
function clampB(v){ v=Math.floor(v); return (v<0)?0:((v>255)?255:v); }
function barC(w,h,rgb){ var c=mkc(w,h), x=c.getContext('2d'), d=x.createImageData(w,h), a=d.data, i, j, o, k; for(j=0;j<h;j++){ k=1-j/Math.max(1,h-1); for(i=0;i<w;i++){ o=(j*w+i)*4; a\[o]=clampB(rgb\[0]*k); a\[o+1]=clampB(rgb\[1]*k); a\[o+2]=clampB(rgb\[2]*k); a\[o+3]=255; } } x.putImageData(d,0,0); return c; }
function ringC(d){ var dd=sz(d), c=mkc(dd+4,dd+4), x=c.getContext('2d'); x.lineWidth=2; x.strokeStyle='rgb(27,37,80)'; x.beginPath(); x.ellipse((dd+4)/2,(dd+4)/2,(dd+3)/2-1,(dd+3)/2-1,0,0,Math.PI*2); x.stroke(); x.strokeStyle='#fff'; x.beginPath(); x.ellipse((dd+4)/2,(dd+4)/2,(dd-1)/2-1,(dd-1)/2-1,0,0,Math.PI*2); x.stroke(); return c; }
function colorBody(current,recent){
 var hx=lo('hexa'), gridW=8*COLOR.pitch\[0]-(COLOR.pitch\[0]-hx\[0]), rowsN=6, gridH=rowsN*COLOR.pitch\[1]-(COLOR.pitch\[1]-hx\[1]), cap=COLOR.cap, recH=recent.length?(COLOR.recentGap+cap+hx\[1]):0, rightW=COLOR.spec\[0]+20+COLOR.barW, need=gridW+COLOR.gap+rightW+COLOR.frame\[0], ph=PILL.h;
 var fieldsH=COLOR.frame\[2]+18+ph*2+16;
 if(recent.length) fieldsH=Math.max(fieldsH,gridH+COLOR.recentGap+cap+hx\[1]-COLOR.spec\[1]-COLOR.frame\[1]);
 var h=Math.max(cap+gridH+recH,cap+COLOR.frame\[1]+COLOR.spec\[1]+fieldsH);
 return new Block(h,need,function(L,x,y,w){
  var x0=x+fdiv(w-need,2), i, cx, cy, c;
  CUR.parts.color={L:L,x0:x0,y:y,gridW:gridW,gridH:gridH,rightW:rightW,cap:cap,hx:hx,cells:new Array(),recent:recent,brk:null};
  L.text('Presets',x0,y+12,16,'bold',SOFT,'left',0,1);
  for(i=0;i<PRESETS.length;i++){ cx=i%8; cy=Math.floor(i/8); c=L.put(tintC('hexa',PRESETS\[i]),x0+cx*COLOR.pitch\[0],y+cap+cy*COLOR.pitch\[1]); c.className+=' hot sw'; c.setAttribute('data-c',PRESETS\[i]); CUR.parts.color.cells.push({c:c,hex:PRESETS\[i],x:x0+cx*COLOR.pitch\[0],y:y+cap+cy*COLOR.pitch\[1]}); }
  if(recent.length){ var ry=y+cap+gridH+COLOR.recentGap; L.text('Recent',x0,ry+12,16,'bold',SOFT,'left',0,1); for(i=0;i<Math.min(8,recent.length);i++){ c=L.put(tintC('hexa',recent\[i]),x0+i*COLOR.pitch\[0],ry+cap); c.className+=' hot sw'; c.setAttribute('data-c',recent\[i]); CUR.parts.color.cells.push({c:c,hex:recent\[i],x:x0+i*COLOR.pitch\[0],y:ry+cap,rec:1}); } }
  var rx=x0+gridW+COLOR.gap, sy=y+cap+COLOR.frame\[1];
  L.text('Custom',rx,y+12,16,'bold',SOFT,'left',0,1);
  L.put(nineD('area',rightW+2*COLOR.frame\[0],COLOR.spec\[1]+COLOR.frame\[1]+COLOR.frame\[2],AREA.slice\[0],AREA.slice\[1],AREA.slice\[2],AREA.slice\[3]),rx-COLOR.frame\[0],sy-COLOR.frame\[1]);
  var sp=L.put(specC(sz(COLOR.spec\[0]),sz(COLOR.spec\[1]),1),rx,sy); sp.className+=' hot spec';
  var bx=rx+COLOR.spec\[0]+20, bar=L.put(barC(sz(COLOR.barW),sz(COLOR.spec\[1]),\[255,0,0]),bx,sy); bar.className+=' hot vbar';
  var mk=cvRaw('ring'), tick=mkc(sz(COLOR.barW+8),Math.max((G.set==='1440')?3:4,sz(4)));
  tick.getContext('2d').fillStyle='#fff'; tick.getContext('2d').fillRect(0,0,tick.width,tick.height);
  L.host.appendChild(mk); L.host.appendChild(tick); mk.style.pointerEvents='none'; tick.style.pointerEvents='none';
  var fy=sy+COLOR.spec\[1]+COLOR.frame\[2]+18;
  L.put(fitC('pill',230),rx,fy);
  var inp=inputEl('fld',rx+28,fy+fdiv(ph,2),180,POP.body,'reg',NAVY,'left',0); inp.style.left=(parseFloat(inp.style.left)-L.ox)+'px'; inp.style.top=(parseFloat(inp.style.top)-L.oy)+'px'; inp.maxLength=7; L.host.appendChild(inp); CUR.parts.input=inp;
  var prevX=rx+rightW-hx\[0], prevY=fy+fdiv(ph-hx\[1],2);
  var fy2=fy+ph+16; if(recent.length) fy2=Math.max(fy2,y+cap+gridH+COLOR.recentGap+cap+fdiv(hx\[1]-ph,2));
  var cw=fdiv(rightW-24,3), rgbIn=new Array(), lbl=\['R','G','B'];
  for(i=0;i<3;i++){ var cx2=rx+i*(cw+12); L.put(fitC('pill',cw),cx2,fy2); L.text(lbl\[i],cx2+22,fy2+fdiv(ph,2),16,'bold',NAVY,'left',0,1); var ri=inputEl('fld',cx2+40,fy2+fdiv(ph,2),cw-64,POP.body,'reg',NAVY,'right',0); ri.style.left=(parseFloat(ri.style.left)-L.ox)+'px'; ri.style.top=(parseFloat(ri.style.top)-L.oy)+'px'; ri.maxLength=3; L.host.appendChild(ri); rgbIn.push(ri); }
  CUR.parts.color.sp=sp; CUR.parts.color.bar=bar; CUR.parts.color.mk=mk; CUR.parts.color.tick=tick; CUR.parts.color.rx=rx; CUR.parts.color.sy=sy; CUR.parts.color.bx=bx; CUR.parts.color.prev={x:prevX,y:prevY,c:null}; CUR.parts.color.rgb=rgbIn;
  CUR.parts.color.hsv=rgbHsv.apply(null,hexRgb(current)); paintColor('');
 });
}
function paintColor(skip){
 var C=CUR.parts.color; if(!C) return; var L=C.L, h=C.hsv, rgb=hsvRgb(h\[0],h\[1],h\[2]), hex=rgbHex(rgb), top=hsvRgb(h\[0],h\[1],1), i;
 if(skip!=='hex') CUR.parts.input.value=hex;
 if(skip!=='rgb'){ for(i=0;i<3;i++) C.rgb\[i].value=String(rgb\[i]); }
 var nb=barC(sz(COLOR.barW),sz(COLOR.spec\[1]),top); C.bar.getContext('2d').drawImage(nb,0,0);
 var mk=C.mk, rl=lo('ring'); L.putF(mk,fxa(C.rx+ptrunc(h\[0]*COLOR.spec\[0])-fdiv(rl\[0],2)),fya(C.sy+ptrunc((1-h\[1])*COLOR.spec\[1])-fdiv(rl\[1],2)));
 C.tick.style.left=(fxa(C.bx-4)-L.ox)+'px'; C.tick.style.top=(fya(C.sy+ptrunc((1-h\[2])*COLOR.spec\[1])-2)-L.oy)+'px';
 if(C.prev.c&&C.prev.c.parentNode) C.prev.c.parentNode.removeChild(C.prev.c);
 C.prev.c=L.put(tintC('hexa',hex),C.prev.x,C.prev.y);
 if(C.brk){ for(i=0;i<C.brk.length;i++){ if(C.brk\[i].parentNode) C.brk\[i].parentNode.removeChild(C.brk\[i]); } C.brk=null; }
 var hit=null; for(i=0;i<C.cells.length;i++){ if(C.cells\[i].hex.toLowerCase()===hex.toLowerCase()&&(!hit||(hit.rec&&!C.cells\[i].rec))) hit=C.cells\[i]; }
 if(hit){ var hx=C.hx; C.brk=\[L.put(cvRaw('sel1'),hit.x-11,hit.y-13),L.put(cvRaw('sel2'),hit.x+hx\[0]-21,hit.y-13),L.put(cvRaw('sel3'),hit.x+hx\[0]-21,hit.y+hx\[1]-19),L.put(cvRaw('sel4'),hit.x-11,hit.y+hx\[1]-19)]; for(i=0;i<4;i++) C.brk\[i].style.pointerEvents='none'; }
}
function hintPairs(){
 var m=S.mode, out=new Array(), ei;
 if(m==='confirm'){ if(S.btns.length>1) out.push(\['Left+Right','Move']); out.push(\['Enter',S.btns\[S.cur]]); ei=escIdx(); if(ei>=0&&S.btns.length>1) out.push(\['Esc',S.btns\[ei]]); if(S.stack){ if(out\[0]\[0]==='Left+Right') out\[0]\[0]='Up+Down'; } return out; }
 if(m==='pick') out=\[\['Up+Down','Move'],\['Enter','Choose']]; else if(m==='message') out=\[\['Ctrl+Enter','Confirm']]; else out=\[\['Enter','Confirm']];
 if(S.nul) out.push(\['Esc','Cancel']);
 return out;
}
function buildBody(){
 var m=S.mode;
 if(m==='text'||m==='password') return fieldText(m,S.init,m==='password');
 if(m==='num'||m==='uint') return fieldNumber(S.init);
 if(m==='message') return messageArea(S.init);
 if(m==='color') return colorBody(S.init||'#e84a4a',S.recent);
 return null;
}
function layoutAll(){
 var m=S.mode, labels, body=null, plan, w=null, stack=false, i, vis, room, over=!G.menu;
 if(m==='confirm'){ labels=S.btns.slice(0); }
 else { labels=S.nul?\['Cancel',(m==='pick')?'Choose':'Confirm']:\[(m==='pick')?'Choose':'Confirm']; S.cur=labels.length-1; }
 S.labelsB=labels; S.keys=(m!=='color');
 if(m==='pick'){
  for(vis=PICK.vis;vis>=1;vis--){ body=pickBody(vis); plan=promptPlan(S.title||null,S.msg||null,body,labels,null); room=over?playRoom(S.keys):(G.rh-PLAY.clearTop-PLAY.clearBottom); if(visH(plan.h)<=room) break; }
  S.visRows=Math.min(S.labels.length,vis);
 } else body=buildBody();
 if(over&&!body){ var nat=promptPlan(S.title||null,S.msg||null,null,labels,null); if(crossesParty(visW(nat.w))){ w=POP.w; stack=!rowFits(labels.length); } }
 S.stack=stack;
 plan=promptPlan(S.title||null,S.msg||null,body,stack?labels.slice(0,1):labels,w);
 if(stack) plan.h+=(labels.length-1)*(POP.btnH+POP.stackGap);
 var at=over?abovePlayer(plan.w,plan.h,S.keys):null, xy=at?at:centered(plan.w,plan.h);
 if(!at) xy\[1]=Math.max(PLAY.clearTop-G.dy,Math.min(xy\[1],G.rh-PLAY.clearBottom-G.dy-visH(plan.h)));
 return {plan:plan,body:body,x:xy\[0],y:xy\[1],labels:labels};
}
function build(){
 var lay=layoutAll(), plan=lay.plan, x=lay.x, y=lay.y, pw=plan.w, ph=plan.h, i, op, fw=visW(pw);
 S.box=\[x,y,pw,ph];
 var popL=fxa(x), popT=fya(y), pop=el('div','a grp'), L=new Layer(pop,popL,popT), parts={btn:new Array(),inner:new Array(),late:new Array()};
 CUR.parts=parts; CUR.L=L;
 pop.style.left=popL+'px'; pop.style.top=popT+'px';
 var fr=nineD('popup',pw,ph,26,59,26,26); L.put(fr,x,y); parts.frame=fr;
 var hd=el('div','hit head'); hd.style.left='0px'; hd.style.top='0px'; hd.style.width=sz(visW(pw))+'px'; hd.style.height=sz(POP.head)+'px'; pop.appendChild(hd); parts.head=hd;
 parts.inner.push(L.text(WORDS\[S.mode]||'Text',x,y+POP.headCy,30,'bold',WHITE,'center',fw,1));
 var fx0=x, fy0=y+POP.head;
 for(i=0;i<plan.ops.length;i++){
  op=plan.ops\[i];
  if(op.k==='name') parts.inner.push(L.text(op.t,x,y+op.y,op.px,'bold',NAVY,'center',fw));
  else if(op.k==='line') parts.inner.push(L.text(op.t,x,y+op.y,op.px,'reg',NAVY,'center',fw));
  else if(op.k==='col') parts.inner.push(L.text(op.t,fx0+op.x,y+op.y,op.px,'reg',NAVY));
  else if(op.k==='msgscroll'){ parts.msg=op; parts.msgScroll=scrollbar(L,x+fw-POP.padSide+18,y+op.top+4,op.h-8,0,op.frac); parts.msgFirst=0; parts.msgX=fx0+op.x; parts.msgY=y; }
  else if(op.k==='body') lay.body.draw(L,fx0+POP.padSide,y+op.y,fw-2*POP.padSide);
  else if(op.k==='buttons') drawButtons(L,x,y+op.y,fw,lay.labels);
 }
 S.popL=popL; S.popT=popT; S.popW=sz(pw); S.popH=sz(ph);
 var keys=null;
 if(!G.menu){ if(S.keys) keys=keysUnder(x,y,pw,ph); }
 else keys=menuHints();
 return {pop:pop,keys:keys,x:x,y:y,pw:pw,ph:ph};
}
function drawButtons(L,x,by,fw,labels){
 var parts=CUR.parts, cx=x+fdiv(fw,2), i, xs, bx;
 if(S.stack){ bx=btnXs(cx,1)\[0]; xs=new Array(); for(i=0;i<labels.length;i++) xs.push(\[bx,by+i*(POP.btnH+POP.stackGap)]); }
 else { var a=btnXs(cx,labels.length); xs=new Array(); for(i=0;i<a.length;i++) xs.push(\[a\[i],by]); }
 for(i=0;i<labels.length;i++){
  var b={x:xs\[i]\[0],y:xs\[i]\[1],label:labels\[i]};
  b.on=L.put(cvRaw('btn_on'),b.x,b.y); b.idle=L.put(cvRaw('btn_idle'),b.x,b.y);
  var fb=faceBox(b.on), fl=fxa(b.x)-L.ox+(fb\[0]+fb\[2])/2, ft=fya(b.y)-L.oy+(fb\[1]+fb\[3])/2;
  b.ton=L.text(labels\[i],b.x,b.y+35,24,'bold',WHITE,'center',POP.btnW); b.tidle=L.text(labels\[i],b.x,b.y+35,24,'bold',NAVY,'center',POP.btnW);
  var tw=twf(labels\[i],'bold',24), m=fm('bold',fpx(24)), base=ft+(m.ca-m.cd)/2;
  b.ton.style.left=(fl-tw/2)+'px'; b.tidle.style.left=(fl-tw/2)+'px'; b.ton.style.top=(base-m.asc)+'px'; b.tidle.style.top=(base-m.asc)+'px';
  b.focus=L.put(cvRaw('btn_focus'),b.x-18,b.y-14);
  var hb=el('div','hit btn'); hb.style.left=(fxa(b.x)-L.ox)+'px'; hb.style.top=(fya(b.y)-L.oy)+'px'; hb.style.width=sz(POP.btnW)+'px'; hb.style.height=sz(POP.btnH)+'px'; hb.setAttribute('data-b',String(i)); L.host.appendChild(hb);
  b.hit=hb; parts.btn.push(b);
 }
 paintButtons();
}
function paintButtons(){
 var bs=CUR.parts.btn, i, on;
 for(i=0;i<bs.length;i++){ on=(i===S.cur); bs\[i].on.style.visibility=on?'visible':'hidden'; bs\[i].ton.style.visibility=on?'visible':'hidden'; bs\[i].idle.style.visibility=on?'hidden':'visible'; bs\[i].tidle.style.visibility=on?'hidden':'visible'; bs\[i].focus.style.visibility=on?'visible':'hidden'; }
}
function keysUnder(x,y,pw,ph){
 var vw=visW(pw), vh=visH(ph), cx=x+G.dx+vw/2, cy=y+G.dy+vh+PLAY.keysGap+PLAY.keysH/2, pairs=hintPairs();
 var probe=hintDraws(null,0,pairs,INK), left=probe.first;
 var sdx=pyround(cx+(HF.right-left)/2-HF.right), sdy=pyround(cy-HF.cy);
 var host=el('div','a grp keys'), L=new Layer(host,0,0), r=drawHints(L,sdx,sdy,pairs,INK);
 return host;
}
function menuHints(){
 var host=el('div','a grp keys'), L=new Layer(host,0,0), sdx=G.rw-1920, sdy=G.rh-1080, ox=G.dx, oy=G.dy;
 G.dx=sdx; G.dy=sdy; L.put(cvRaw('hintband'),HF.bandX,HF.bandY); G.dx=ox; G.dy=oy;
 drawHints(L,sdx,sdy,hintPairs(),null);
 return host;
}
function viewToPane(xf,yf){ var t=G.t||1; if(t===1) return \[G.px0+xf,G.py0+yf]; return \[G.px0+G.W/2+(xf-G.FW/2)*t,G.py0+G.H/2+(yf-G.FH/2)*t]; }
function rectOf(e){ var r={x0:1e9,y0:1e9,x1:-1e9,y1:-1e9}, k=e.querySelectorAll('canvas,.nine,.t,input,textarea,.hit'), i, ox=parseFloat(e.style.left)||0, oy=parseFloat(e.style.top)||0, a, b, w, h;
 for(i=0;i<k.length;i++){ a=parseFloat(k\[i].style.left)||0; b=parseFloat(k\[i].style.top)||0; w=k\[i].offsetWidth||k\[i].width||0; h=k\[i].offsetHeight||k\[i].height||0; r.x0=Math.min(r.x0,ox+a); r.y0=Math.min(r.y0,oy+b); r.x1=Math.max(r.x1,ox+a+w); r.y1=Math.max(r.y1,oy+b+h); }
 return r; }
var MARGIN=24;
function placeControl(rects){
 var t=G.t||1, x0, y0, x1, y1, i, p0, p1;
 if(G.menu){ x0=0; y0=0; x1=G.FW; y1=G.FH; }
 else { x0=1e9; y0=1e9; x1=-1e9; y1=-1e9; for(i=0;i<rects.length;i++){ x0=Math.min(x0,rects\[i].x0); y0=Math.min(y0,rects\[i].y0); x1=Math.max(x1,rects\[i].x1); y1=Math.max(y1,rects\[i].y1); } x0=Math.floor(x0)-MARGIN; y0=Math.floor(y0)-MARGIN; x1=Math.ceil(x1)+MARGIN; y1=Math.ceil(y1)+MARGIN; }
 p0=viewToPane(x0,y0); p1=viewToPane(x1,y1);
 var px=Math.round(p0\[0]), py=Math.round(p0\[1]), pw=Math.round(p1\[0])-px, ph=Math.round(p1\[1])-py;
 CUR.ctl={x:px,y:py,w:pw,h:ph,vx:x0,vy:y0};
 if(t===1){ root.style.transform='translate('+(-x0)+'px,'+(-y0)+'px)'; }
 else { root.style.transform='translate('+(G.px0+G.W/2-G.FW/2*t-px)+'px,'+(G.py0+G.H/2-G.FH/2*t-py)+'px) scale('+t+')'; }
 wsc(CTL,{pos:(px+PAN.x)+','+(py+PAN.y),size:pw+'x'+ph});
}
function veil(on){ var v=document.getElementById('veil'); v.style.display=on?'block':'none'; v.style.width=G.FW+'px'; v.style.height=G.FH+'px'; }
function setPrompt(pk){ var o=null; try{ o=JSON.parse(dec(pk)); }catch(e){ o=null; } if(!o) return; PEND=o; if(ARTOK) show(); }
function pickBegin(){ S.pend=new Array(); }
function pickAdd(j){ if(!S.pend) S.pend=new Array(); var a=null, i; try{ a=JSON.parse(dec(j)); }catch(e){ a=null; } if(a&&a.length){ for(i=0;i<a.length;i++) S.pend.push(String(a\[i])); } }
function show(){
 var o=PEND; PEND=null; if(!o) return;
 setGeo(o.g||{});
 var old=CUR.pop, oldKeys=CUR.keys, wasOpen=S.showing||CLOSING;
 if(CLOSING){ clearTimeout(CLOSING.t); CLOSING=null; }
 S.seq=+o.seq; S.mode=String(o.mode); S.nul=(S.mode==='confirm')?1:((+o.nul)?1:0); S.title=o.title?String(o.title):''; S.msg=o.msg?String(o.msg):''; S.init=o.init?String(o.init):''; S.btns=new Array(); S.recent=new Array(); S.cur=0; S.first=0; S.filt=''; S.mw=+o.mw||0; S.mh=+o.mh||0;
 var i, bb=o.btns||new Array(); for(i=0;i<bb.length;i++) S.btns.push(String(bb\[i])); if(S.mode==='confirm'&&!S.btns.length) S.btns.push('Ok');
 var rc=String(o.recent||'').split(','); for(i=0;i<rc.length&&S.recent.length<8;i++){ if(/^#\[0-9a-f]{6}$/i.test(rc\[i])) S.recent.push(rc\[i].toLowerCase()); }
 if(S.mode==='num'||S.mode==='uint'){ S.init=(S.mode==='uint')?digits(S.init):numf(S.init); }
 if(S.mode==='color'){ S.init=/^#\[0-9a-f]{6}$/i.test(S.init)?S.init.toLowerCase():''; }
 S.labels=S.pend||new Array(); S.pend=null; S.lw=new Array(); S.lower=new Array(); S.vis=new Array();
 if(S.mode==='pick'){ for(i=0;i<S.labels.length;i++){ S.lw.push(width(clip(S.labels\[i]),'reg',POP.body)); S.lower.push(S.labels\[i].toLowerCase()); S.vis.push(i); } var sv=(+S.init||0)-1; S.sel=(sv>=0&&sv<S.labels.length)?sv:0; S.first=0; }
 MSGLINES=AREA.lines;
 PAN={x:0,y:0};
 veil(!!G.menu);
 var b=build(), stage=document.getElementById('stage');
 stage.appendChild(b.pop); if(b.keys) stage.appendChild(b.keys);
 CUR.pop=b.pop; CUR.keys=b.keys; CUR.b=b;
 if(S.mode==='pick'){ fixFirst(); renderPick(); }
 var rects=\[rectOf(b.pop)]; if(b.keys) rects.push(rectOf(b.keys));
 if(old&&wasOpen){ rects.push(rectOf(old)); if(oldKeys) rects.push(rectOf(oldKeys)); ghostOut(old,oldKeys); }
 else { if(old&&old.parentNode) old.parentNode.removeChild(old); if(oldKeys&&oldKeys.parentNode) oldKeys.parentNode.removeChild(oldKeys); }
 placeControl(rects);
 if(old&&wasOpen) setTimeout(function(){ if(CUR.b===b) placeControl(b.keys?\[rectOf(b.pop),rectOf(b.keys)]:\[rectOf(b.pop)]); },140);
 S.busy=false; S.showing=true;
 animIn(b,(old&&wasOpen)?35:0);
 wsc(CTL,{'is-visible':'true','focus':'true'});
 focusInput();
 topic({npage:'shown',seq:S.seq});
}
function clip(t){ t=String(t); return (t.length>400)?t.substring(0,400):t; }
function digits(v){ var o='', i, c; v=String(v); for(i=0;i<v.length;i++){ c=v.charCodeAt(i); if(c>=48&&c<=57) o+=v.charAt(i); } return o; }
function numf(v){ var o='', dot=false, i, c; v=String(v); for(i=0;i<v.length;i++){ c=v.charCodeAt(i); if(c>=48&&c<=57) o+=v.charAt(i); else if(c===45&&o.length===0) o+='-'; else if(c===46&&!dot){ dot=true; o+='.'; } } return o; }
function hexf(v){ var o='', i, c; v=String(v).toLowerCase(); for(i=0;i<v.length&&o.length<6;i++){ c=v.charCodeAt(i); if((c>=48&&c<=57)||(c>=97&&c<=102)) o+=v.charAt(i); } return '#'+o; }
function animIn(b,delay){
 var p=b.pop, d=delay||0, cx=(S.popW/2)+'px '+(S.popH/2)+'px';
 p.style.transformOrigin=cx;
 animateEl(p,\[{opacity:0,transform:'scale(0.96)'},{opacity:1,transform:'scale(1)'}],(d?100:130),EASE.cubicOut,d);
 if(b.keys) animateEl(b.keys,\[{opacity:0},{opacity:1}],100,EASE.lin,d+60);
 var bs=CUR.parts.btn, i; for(i=0;i<bs.length;i++){ animateEl(bs\[i].focus,\[{opacity:0},{opacity:1}],40,EASE.lin,d+130); }
}
function ghostOut(p,k){ animateEl(p,\[{opacity:1},{opacity:0}],70,EASE.quadIn,0); if(k) animateEl(k,\[{opacity:1},{opacity:0}],70,EASE.quadIn,0); setTimeout(function(){ if(p.parentNode) p.parentNode.removeChild(p); if(k&&k.parentNode) k.parentNode.removeChild(k); },80); }
function closeOut(){
 if(!CUR.pop) return; var p=CUR.pop, k=CUR.keys;
 S.showing=false;
 animateEl(p,\[{opacity:1},{opacity:0}],100,EASE.quadIn,0); if(k) animateEl(k,\[{opacity:1},{opacity:0}],80,EASE.lin,0);
 var v=document.getElementById('veil'); if(G.menu) animateEl(v,\[{opacity:1},{opacity:0}],120,EASE.lin,0);
 CLOSING={t:setTimeout(function(){ CLOSING=null; if(S.showing) return; wsc(CTL,{'is-visible':'false'}); veil(false); if(p.parentNode) p.parentNode.removeChild(p); if(k&&k.parentNode) k.parentNode.removeChild(k); if(CUR.pop===p){ CUR.pop=null; CUR.keys=null; } },130)};
}
function pressFx(b,then){
 var e=\[b.on,b.idle,b.ton,b.tidle,b.focus], i;
 for(i=0;i<e.length;i++){ animateEl(e\[i],\[{transform:'translateY(0px) scale(1)',filter:'brightness(1.25)'},{transform:'translateY('+sz(2)+'px) scale(0.97)',filter:'brightness(1)',offset:0.45},{transform:'translateY(0px) scale(1)',filter:'brightness(1)'}],220,EASE.backOut,0); }
 setTimeout(then,110);
}
function deny(){
 var p=CUR.pop; if(!p) return; var a=sz(7), b=-sz(4), c=sz(2);
 animateEl(p,\[{transform:'translateX(0px)'},{transform:'translateX('+a+'px)',offset:0.25},{transform:'translateX('+b+'px)',offset:0.5},{transform:'translateX('+c+'px)',offset:0.75},{transform:'translateX(0px)'}],180,EASE.lin,0);
 if(CUR.keys) animateEl(CUR.keys,\[{opacity:1},{opacity:0.45,offset:0.3},{opacity:1}],220,EASE.lin,0);
}
function moveCur(d){ var n=CUR.parts.btn.length; if(n<2) return; var c=Math.max(0,Math.min(n-1,S.cur+d)); if(c===S.cur) return; S.cur=c; paintButtons(); var f=CUR.parts.btn\[c].focus; animateEl(f,\[{opacity:0.4},{opacity:1}],80,EASE.cubicOut,0); if(!G.menu||true) refreshKeys(); }
function refreshKeys(){ if(!CUR.keys) return; var k=CUR.keys, nk=null, b=CUR.b; if(!G.menu){ if(S.keys) nk=keysUnder(b.x,b.y,b.pw,b.ph); } else nk=menuHints(); if(nk){ k.parentNode.insertBefore(nk,k); k.parentNode.removeChild(k); CUR.keys=nk; } }
function focusInput(){ try{ var i=CUR.parts.input; if(i){ i.focus(); if(i.tagName==='TEXTAREA'){ i.selectionStart=i.value.length; i.selectionEnd=i.value.length; } else if(S.mode!=='pick') i.select(); } else document.getElementById('stage').focus(); }catch(e){} }
function submitOk(){
 if(S.busy||!S.showing) return; var v='', i=CUR.parts.input;
 if(S.mode==='pick'){ if(S.sel<0||S.sel>=S.vis.length){ deny(); return; } v=String(S.vis\[S.sel]+1); }
 else if(S.mode==='confirm'){ v=String(S.cur+1); }
 else if(S.mode==='message'){ v=i.value; }
 else { v=i.value; if(S.mode==='num') v=numf(v); else if(S.mode==='uint') v=digits(v); else if(S.mode==='color') v=hexf(v); }
 S.busy=true; var b=CUR.parts.btn\[CUR.parts.btn.length-1]; if(S.mode==='confirm') b=CUR.parts.btn\[S.cur];
 pressFx(b,function(){ topic({npage:'ok',seq:S.seq,v:v}); });
}
function fire(i){ if(S.busy||!S.showing) return; if(i<0||i>=CUR.parts.btn.length) return; S.cur=i; paintButtons(); S.busy=true; pressFx(CUR.parts.btn\[i],function(){ topic({npage:'ok',seq:S.seq,v:String(i+1)}); }); }
function submitNo(){
 if(S.busy||!S.showing) return;
 if(S.mode==='confirm'){ var ei=escIdx(); if(ei>=0) fire(ei); else deny(); return; }
 if(!S.nul){ deny(); return; }
 S.busy=true; pressFx(CUR.parts.btn\[0],function(){ topic({npage:'no',seq:S.seq}); });
}
function fixFirst(){ var P=CUR.parts.pick, vis=P?P.vis:S.visRows; if(S.sel>=0){ if(S.sel<S.first) S.first=S.sel; else if(S.sel>=S.first+vis) S.first=S.sel-vis+1; } S.first=Math.max(0,Math.min(S.first,Math.max(0,S.vis.length-vis))); }
function moveSel(d){ if(!S.vis.length) return; var s=(S.sel<0)?((d>0)?0:S.vis.length-1):Math.max(0,Math.min(S.vis.length-1,S.sel+d)); if(s===S.sel) return; S.sel=s; fixFirst(); renderPick(); }
function applyFilter(){ var q=CUR.parts.input.value.toLowerCase(), i; S.vis=new Array(); for(i=0;i<S.labels.length;i++){ if(q===''||S.lower\[i].indexOf(q)>=0) S.vis.push(i); } S.sel=S.vis.length?0:-1; S.first=0; renderPick(); }
function stepNum(d){ var i=CUR.parts.input, v=(S.mode==='uint')?digits(i.value):numf(i.value), n=parseFloat(v); if(isNaN(n)) n=0; n=n+d; if(S.mode==='uint'&&n<0) n=0; var s=String(Math.round(n*10)/10); if(S.mode==='uint') s=String(Math.max(0,Math.round(n))); i.value=s; var a=(d>0)?CUR.parts.up:CUR.parts.dn; animateEl(a,\[{transform:'scale(1)',filter:'brightness(1.25)'},{transform:'scale(0.94)',offset:0.5},{transform:'scale(1)',filter:'brightness(1)'}],80,EASE.cubicOut,0); animateEl(i,\[{transform:'translateY('+(d>0?sz(8):-sz(8))+'px)',opacity:0.2},{transform:'translateY(0px)',opacity:1}],120,EASE.backOut,0); }
function growMsg(){ var A=CUR.parts.area, ta=CUR.parts.input; if(!A) return; var need=Math.ceil(ta.scrollHeight/sz(POP.linePitch)), mx=maxMsgLines(); if(need>MSGLINES&&MSGLINES<mx){ MSGLINES=Math.min(mx,need); rebuildKeep(); } }
function maxMsgLines(){ var room=G.menu?(G.rh-PLAY.clearTop-PLAY.clearBottom):playRoom(true); var base=visH(CUR.b.ph)-MSGLINES*POP.linePitch; return Math.max(AREA.lines,Math.min(24,Math.floor((room-base)/POP.linePitch))); }
function rebuildKeep(){
 var ta=CUR.parts.input, v=ta.value, ss=ta.selectionStart, se=ta.selectionEnd, old=CUR.pop, ok=CUR.keys, oldH=S.popH;
 S.init=v; var b=build(), stage=document.getElementById('stage');
 stage.appendChild(b.pop); if(b.keys) stage.appendChild(b.keys);
 if(old.parentNode) old.parentNode.removeChild(old); if(ok&&ok.parentNode) ok.parentNode.removeChild(ok);
 CUR.pop=b.pop; CUR.keys=b.keys; CUR.b=b;
 placeControl(b.keys?\[rectOf(b.pop),rectOf(b.keys)]:\[rectOf(b.pop)]);
 var nt=CUR.parts.input; nt.value=v; nt.focus(); nt.selectionStart=ss; nt.selectionEnd=se;
 animateEl(CUR.parts.frame,\[{transform:'translateY(0px)'},{transform:'translateY(0px)'}],120,EASE.cubicOut,0);
}
document.addEventListener('input',function(e){
 var t=e.target, i=CUR.parts.input;
 if(t===i){
  if(S.mode==='pick'){ applyFilter(); return; }
  if(S.mode==='num'){ var d=numf(t.value); if(d!==t.value) t.value=d; }
  else if(S.mode==='uint'){ var d2=digits(t.value); if(d2!==t.value) t.value=d2; }
  else if(S.mode==='color'){ var h=hexf(t.value); if(h!==t.value) t.value=h; if(/^#\[0-9a-f]{6}$/.test(t.value)){ CUR.parts.color.hsv=rgbHsv.apply(null,hexRgb(t.value)); paintColor('hex'); } }
  else if(S.mode==='message') growMsg();
  return;
 }
 var C=CUR.parts.color; if(C&&C.rgb.indexOf(t)>=0){ var r=new Array(), k; for(k=0;k<3;k++){ var dv=digits(C.rgb\[k].value); if(dv!==C.rgb\[k].value) C.rgb\[k].value=dv; r.push(Math.min(255,parseInt(dv||'0',10))); } C.hsv=rgbHsv(r\[0],r\[1],r\[2]); paintColor('rgb'); }
});
document.addEventListener('keydown',function(e){
 var k=e.key; if(!S.showing) return;
 if(k==='Escape'){ submitNo(); e.preventDefault(); return; }
 if(S.mode==='message'){ if(k==='Enter'&&e.ctrlKey){ submitOk(); e.preventDefault(); } return; }
 if(S.mode==='pick'){ if(k==='ArrowDown'){ moveSel(1); e.preventDefault(); } else if(k==='ArrowUp'){ moveSel(-1); e.preventDefault(); } else if(k==='PageDown'){ moveSel(S.visRows); e.preventDefault(); } else if(k==='PageUp'){ moveSel(-S.visRows); e.preventDefault(); } else if(k==='Enter'){ submitOk(); e.preventDefault(); } return; }
 if(S.mode==='confirm'){
  if(k==='ArrowLeft'||(k==='Tab'&&e.shiftKey)||(S.stack&&k==='ArrowUp')){ moveCur(-1); e.preventDefault(); }
  else if(k==='ArrowRight'||k==='Tab'||(S.stack&&k==='ArrowDown')){ moveCur(1); e.preventDefault(); }
  else if(k==='Enter'){ fire(S.cur); e.preventDefault(); }
  else if(k==='1'||k==='2'||k==='3'){ var n=(+k)-1; if(n<CUR.parts.btn.length){ fire(n); e.preventDefault(); } }
  return;
 }
 if((S.mode==='num'||S.mode==='uint')&&(k==='ArrowUp'||k==='ArrowDown')){ stepNum((k==='ArrowUp')?1:-1); e.preventDefault(); return; }
 if(k==='Enter'){ submitOk(); e.preventDefault(); }
});
var CPICK=null;
function colorAt(e){ var C=CUR.parts.color, r=CPICK.getBoundingClientRect(), fx=Math.max(0,Math.min(1,(e.clientX-r.left)/r.width)), fy=Math.max(0,Math.min(1,(e.clientY-r.top)/r.height)); if(CPICK===C.sp){ C.hsv\[0]=Math.min(0.9999,fx); C.hsv\[1]=1-fy; } else C.hsv\[2]=1-fy; paintColor(''); }
document.addEventListener('pointerdown',function(e){
 if(e.button!==0) return; var t=e.target;
 if(t.classList.contains('head')&&!G.menu&&CUR.ctl){ DRAG={sx:e.screenX,sy:e.screenY,x:PAN.x,y:PAN.y}; try{ t.setPointerCapture(e.pointerId); }catch(err){} e.preventDefault(); return; }
 if(t.classList.contains('spec')||t.classList.contains('vbar')){ CPICK=t; try{ t.setPointerCapture(e.pointerId); }catch(err){} colorAt(e); e.preventDefault(); return; }
});
document.addEventListener('pointermove',function(e){ if(DRAG){ PAN.x=DRAG.x+(e.screenX-DRAG.sx); PAN.y=DRAG.y+(e.screenY-DRAG.sy); schedPan(); } else if(CPICK) colorAt(e); });
document.addEventListener('pointerup',function(e){ if(DRAG){ DRAG=null; flushPan(); focusInput(); } if(CPICK){ colorAt(e); CPICK=null; } });
var PANQ=false;
function schedPan(){ if(!PANQ){ PANQ=true; requestAnimationFrame(flushPan); } }
function flushPan(){ PANQ=false; if(!CUR.ctl) return; var c=CUR.ctl, minX=G.px0-c.x, minY=G.py0-c.y, maxX=G.px0+G.W-c.x-c.w, maxY=G.py0+G.H-c.y-c.h; PAN.x=Math.max(Math.min(minX,maxX),Math.min(Math.max(minX,maxX),PAN.x)); PAN.y=Math.max(Math.min(minY,maxY),Math.min(Math.max(minY,maxY),PAN.y)); wsc(CTL,{pos:(c.x+PAN.x)+','+(c.y+PAN.y)}); }
document.addEventListener('click',function(e){
 var t=e.target;
 if(t.classList.contains('btn')){ var i=+t.getAttribute('data-b'), lab=S.labelsB\[i]; if(S.mode==='confirm') fire(i); else if(S.nul&&i===0) submitNo(); else submitOk(); return; }
 if(t.classList.contains('row')){ S.sel=+t.getAttribute('data-r'); renderPick(); focusInput(); return; }
 if(t.classList.contains('arrow')){ stepNum(+t.getAttribute('data-step')); focusInput(); return; }
 if(t.classList.contains('sw')){ var C=CUR.parts.color; C.hsv=rgbHsv.apply(null,hexRgb(t.getAttribute('data-c'))); paintColor(''); return; }
});
document.addEventListener('dblclick',function(e){ var t=e.target; if(t.classList.contains('row')){ S.sel=+t.getAttribute('data-r'); renderPick(); submitOk(); } });
document.addEventListener('wheel',function(e){ if(S.mode!=='pick'||!CUR.parts.pick) return; var d=(e.deltaY>0)?1:-1, P=CUR.parts.pick; S.first=Math.max(0,Math.min(Math.max(0,S.vis.length-P.vis),S.first+d)); renderPick(); e.preventDefault(); },{passive:false});
document.addEventListener('mouseover',function(e){ var t=e.target; if(t.classList.contains('btn')&&S.mode==='confirm'){ var i=+t.getAttribute('data-b'); if(i!==S.cur){ S.cur=i; paintButtons(); refreshKeys(); } } });
window.addEventListener('focus',function(){ if(S.showing) setTimeout(function(){ var i=CUR.parts.input; if(i&&document.activeElement!==i){ try{ i.focus(); }catch(err){} } },0); });
document.addEventListener('pointerup',function(e){ var t=e.target; if(!S.showing||t.tagName==='INPUT'||t.tagName==='TEXTAREA') return; setTimeout(function(){ var i=CUR.parts.input; if(i&&document.activeElement!==i){ try{ i.focus(); }catch(err){} } },0); });
document.addEventListener('contextmenu',function(e){ e.preventDefault(); });
function deny201(){ deny(); }
ARTCB=function(){ if(PEND) show(); };
function boot(){ LIVE=true; topic({npage:'ready'}); }
if(window.BYOND){ boot(); } else { window.addEventListener('byond-ready',boot); }

</script></body></html>
"}

/proc/GameUICardPageHTML()
	return {"<!DOCTYPE html><html><head><meta charset='utf-8'><title>p201card</title><style>
html,body{margin:0;padding:0;background:transparent;overflow:hidden;width:100%;height:100%}
body{user-select:none;-webkit-user-select:none;font-kerning:none;font-variant-ligatures:none;cursor:default}
#root{position:absolute;left:0;top:0;transform-origin:0 0}
#veil{position:absolute;left:0;top:0;display:none;background:rgba(8,14,30,0.7216)}
#stage{position:absolute;left:0;top:0;outline:0}
.a{position:absolute;left:0;top:0}
.grp{will-change:transform,opacity}
.nine{box-sizing:border-box;border-style:solid;border-color:transparent}
.t{position:absolute;white-space:pre;pointer-events:none;margin:0;padding:0}
.in{position:absolute;margin:0;padding:0;border:0;outline:0;background:transparent;box-sizing:border-box;font-kerning:none}
textarea.in{resize:none;overflow-y:auto;overflow-x:hidden;white-space:pre-wrap;word-wrap:break-word}
textarea.in::-webkit-scrollbar{width:0}
.in::placeholder{color:#5a6aa6;opacity:1}
.hit{position:absolute;background:transparent}
.head{cursor:move}
canvas.a{display:block}
.sh{position:absolute}
.px{image-rendering:pixelated}
.clip{overflow:visible}
.rsz{cursor:nwse-resize}
.bar{cursor:move}
.lk{cursor:pointer}
</style></head><body><div id='root'><div id='veil'></div><div id='stage' tabindex='-1'></div></div><script>
var LO={area:\[192,192],arr_dn:\[47,41],arr_up:\[47,41],band:\[832,65],btn_focus:\[328,105],btn_idle:\[291,74],btn_off:\[291,74],btn_on:\[291,74],dbrule:\[1316,74],gmark:\[43,43],hexa:\[57,49],hintband:\[649,43],key_ctrl:\[53,36],key_enter:\[53,36],key_esc:\[53,36],key_sq:\[38,38],pill:\[503,53],pointer:\[60,60],popup:\[192,192],ring:\[18,18],row_brk:\[604,93],row_idle:\[569,60],row_on:\[569,60],scr_thumb:\[8,16],scr_track:\[5,13],secrule:\[423,7],sel1:\[32,32],sel2:\[32,32],sel3:\[32,32],sel4:\[32,32],win:\[192,192],winbar:\[315,49]};
var MET_CH=\[32,33,34,35,36,37,38,39,40,41,42,43,44,45,46,47,48,49,50,51,52,53,54,55,56,57,58,59,60,61,62,63,64,65,66,67,68,69,70,71,72,73,74,75,76,77,78,79,80,81,82,83,84,85,86,87,88,89,90,91,92,93,94,95,96,97,98,99,100,101,102,103,104,105,106,107,108,109,110,111,112,113,114,115,116,117,118,119,120,121,122,123,124,125,126,160,161,162,163,164,165,166,167,168,169,170,171,172,173,174,175,176,177,178,179,180,181,182,183,184,185,186,187,188,189,190,191,192,193,194,195,196,197,198,199,200,201,202,203,204,205,206,207,208,209,210,211,212,213,214,215,216,217,218,219,220,221,222,223,224,225,226,227,228,229,230,231,232,233,234,235,236,237,238,239,240,241,242,243,244,245,246,247,248,249,250,251,252,253,254,255,256,257,258,259,260,261,262,263,264,265,266,267,268,269,270,271,272,273,274,275,276,277,278,279,280,281,282,283,284,285,286,287,288,289,290,291,292,293,294,295,296,297,298,299,300,301,302,303,304,305,306,307,308,309,310,311,312,313,314,315,316,317,318,319,320,321,322,323,324,325,326,327,328,329,330,331,332,333,334,335,336,337,338,339,340,341,342,343,344,345,346,347,348,349,350,351,352,353,354,355,356,357,358,359,360,361,362,363,364,365,366,367,368,369,370,371,372,373,374,375,376,377,378,379,380,381,382,383,8208,8209,8210,8211,8212,8216,8217,8218,8220,8221,8222,8224,8225,8226,8230,8240,8249,8250,8364,8482,8592,8593,8594,8595,8596,8597,9650,9660,9664,9654,9733,9734,215,247,8734,8776,8800,8804,8805];
var ADV={bold16:'458bafb5778b5758aaaaaaaaaa66bcb9dbbbbaacc5abaecdadbabcbfbba888aa59a9a98aa55a5eaaaa788a9d999868c459bbb697d78c7d77c6659a46688efe9bbbbbbfbaaaa5555ccdddddadccccbaa999999f999995555aaaaaaab9aaaa9a9b9b9b9b9b9b9b9bdcba9a9a9a9a9cacacacacadb555555555588a5baaa5a5a8b8b8cacaca8cadadadahgb7b7b7a8a8a8a8b8bbc8cacacacacacafdb9ba9a9a9877b8g555889896fl55de888888gggg88ab8ccbb',bold18:'569cchd5779d6869cccccccccc67dedafdcddbced6bdbgdfcfcccddhdcc999bb5ababa8bb56b5gbbbb899baeaaa969d56acdc6a8f89d8f88e776bc57799gggaddddddgdbbbb6666edfffffbfddddccbaaaaaagaaaaa5555bbbbbbbcbbbbbabadadadadadadadadfecbababababaebebebebdbfc656565656599b6dbbb5b5b9c9d9dbdbdb9dbfbfbfbjic8c8c8c9c9c9c9c9ccd9dbdbdbdbdbdbhecaccacaca988c9i55699a9a6ho66ff999999iiii99bc9dedd',bold20:'67aedje688be696adddddddddd77efechedeeddff6cedifhdheddfejeedaaadc6bcbcb9cc66c6hcccc9aacbgbbba7ae67bdee7b9h9af9h99f886cd588aaiiiceeeeeeiedddd6666ffhhhhhcgffffedcbbbbbbibbbbb6666cccccccecccccbcbebebebebebebebegfddbdbdbdbdbfcfcfcfcfche6666666666aac6eccd6d6dadae9fcfcfcafchchchclke9e9e9dadadadadadefafcfcfcfcfcfcjgebedbdbdba99eak667aabab7jq66ghaaaaaakkkkaaceaffee',bold21:'67beejf699bf797beeeeeeeeee78fgfcifeffddgf6dfdigiehfeeffkfeeabadd6cdbdcadd67d6idddd9badbhcccb7bf67cefe7c9iabf9i99g886ce588abijjcffffffjfdddd6666ggiiiiidhffffeedccccccjbcccc6666dddddddfcddddcdcfcfcfcfbfbfbfbfhgedcdcdcdcdcgdgdgdgdfdie6666666666bbd7fddd6d6daeafagdgdgdbgdidididmlf9f9f9ebebebebeaeffafdfdfdfdfdfdkheceecececb99ebl667bbcbb8kr77hibbbbbbllllbbdfbggff',bold22:'67cfekg799cf797beeeeeeeeee88ghgdigfggeehg7dgejgieifefgflgfebbbed7cecedaed67d6jddeeabbdchcccb8bg67dfff8dajabg9ja9h887de698bbjkkdggggggkgeeee7777hgiiiiidiggggfedcccccckcdddd6666dddddddfdddddcecgcgcgcgcgcgcgcgihfedededededhehehehegdif7676767676bbd7gdde6e6ebfagagdgdgdbgdidididomfafafaebebebebfbffgbgdgdgdgdgdgdlhfcfecececb99fbm667bbccc8kt77ijbbbbbbmmmmbbdfbghgg',bold24:'78dgfmh7aadh8a8cffffffffff89hihekhghhffji7ehflikgkhggihnhhgcccff7dfdfebff78e7lfeffbccedjdddc8ch78eghh8ebkbciakbai997eg6a9cclmmehhhhhhmhffff7777iikkkkkfjiiiihgfddddddmdeeee7777efeeeeeheeeeedfdhdhdhdhdhdhdhdhjigfefefefefejfjfjfjfifkg7777777777cce8heef7f7fcgbhbifififcifkekekeqnhbhbhbgcgcgcgcgcghhcieieieieieienjhdhgdgdgdcaagco778ccddd9mv88jlccccccooooccfhciihh',bold26:'79eihoj8bbei8b8dhhhhhhhhhh9ajkjfmihjighkj8gignjmhlihhjiojihdddhg8egegfcgg78g7nggggcddgelfeed9dj79fhii9fcmcdjbmcbkaa8fh7aaddnonfiiiiiiojgggg8888kjmmmmmgljjjjihgeeeeeeoeffff7777gggggggifggggegeieieiejejejejeilkhgfgfgfgfgfkgkgkgkgjgmi8787878787ddg8iggg7g7gdhcjcjgjgjgdjgmgmgmgspicicichdhdhdhdhdhijdjgjgjgjgjgjgolieihehehedbbidq889ddeee9oy88lmddddddqqqqddgidjkjj',bold27:'79eihpj8bbej9c9ehhhhhhhhhhaajljgnjijjhhlk8gjhokmimjiikjpjjidedhg8fhfhfdhh89g8nhghhcedgflfffe9ej79gijj9fcncekcncblaa8gh7badeooogjjjjjjpjhhhh8888lkmmmmmhmkkkkjihffffffofffff8888ghgggggjgggggfhfjfjfjfjfjfjfjfjmlihfhfhfhfhflhlhlhlhkhni8888888888eeg9jggh8h8hdidjdkhkhkhekhmgmgmgtqjcjcjcieieieieidijkdkgkgkgkgkgkgpljfjifififeccier889eefefapz88mneeeeeerrrreehjekljj',bold28:'89fjiqk9bbfj9c9eiiiiiiiiiiaaklkgnkjkkiimk9hkiplninjijlkqkjidedih9ghfhgdhh89h8ohhhhcedhfmgffeaek89gjkjagdodekcocclbb9hi7bbeepppgkkkkkkpkiiii9999llnnnnnhnlllljihggggggpfgggg8888hhhhhhhjghhhhfhfkgkgkgkfkfkfkfknljigigigigigmhmhmhmhkhnj9898989898eeh9khhi8i8iejdkdlhlhlhelhnhnhnhurjcjcjcieieieiejdjjkdlhlhlhlhlhlhqmjfjifififeccjes889eegffaqB99noeeeeeesssseehjellkk',bold29:'89fkjrl9ccfk9d9fjjjjjjjjjjablmlholjllijml9hliqmojokjjlkrlkjefeii9gigiheii89h8pihiidfehgngggfafl89hjkkahdodfldodcmbb9hj7cbefpqqhllllllqliiii9999mmoooooinllllkjiggggggqghhhh8888hihhhhhkhhhhhgiglglglglglglglglomjihihihihihmimimimiliok9898989898ffh9lhhi8i8iejelemimimifmiohohohvskdkdkdjfjfjfjfjejklelhlhlhlhlhlhrnkgkjgjgjgfddkft88affgfgarC99npffffffttttffikfmmll',bold30:'8agkjsl9ccgladafjjjjjjjjjjbbmnmhplklljjnm9iljqmpjpljkmlsllkefeji9hjgjheji99i9qiijjdfeigohhhfbfm8ahkllbhepefmdpddnbb9ij8cbffqrrhllllllrljjjj9999nmpppppiommmmljihhhhhhrghhhh9999iiiiiiilhiiiihjhlhlhlhlglglglglonkjhjhjhjhjhnjnjnjnjmipk9999999999ffi9liij9j9jekelemimimifmipipipiwtldldldjfjfjfjfkeklmemimimimimimisolhlkhkhkhfddkfu99affhggbsD99oqffffffuuuuffilfmnll',bold32:'9ahmlunaddhmaeagllllllllllbcnonjrnlnnklpnajnksorlqmllnmunmlfgfkjaikhkifkk9aj9skjkkegfjhpiiigbgn9ailmmbierfgnereeoccajl8dcggsttjnnnnnntnkkkkaaaaoorrrrrkqnnnnmlkiiiiiithiiii9999jkjjjjjmjjjjjikininininhnhnhnhnqolkikikikikipkpkpkpknkrma9a9a9a9a9ggjanjjk9k9kflfnfokokokgokrjrjrjyvmememelglglglglflmnfnjnjnjnjnjnjupmimlililigeemgw99bggihibuGaaqrggggggwwwwggkmgoonn',bold34:'9binmwoaeeiobfbhmmmmmmmmmmcdoqoktonoommqpalomupsmsomnpowonmghgmlajliljgllabkaulkllfhgkjrjjjicip9bknoncjftfipftfeqddbkm9edhiuvukoooooovommmmaaaaqpssssslrppppnmljjjjjjvijjjjaaaaklkkkkkokkkkkjljojojojoioioioiosqnmjmjmjmjmjqlqlqlqlplsnaaaaaaaaaahhlbokkmamalgngogplplplhplskskskAxofofofmhmhmhmhngnopgpkpkpkpkpkpkwrnjnmjmjmjhffnhyaabhhjijcwIbbrthhhhhhyyyyhhlohpqoo',bold35:'abionwpbeeiobfbinnnnnnnnnncdprpktpnppmmrqblpmvqtntonnqoxponhihmlbkmjmkgmlablaullmmgihljskjjicipabknpockgugiqfugfrddbln9edhivwvkppppppwpmmmmbbbbrqtttttlsqqqqonlkkkkkkwjkkkkaaaallllllloklllljmjpkpkpkpjpjpjpjpsrnmkmkmkmkmkrmrmrmrmqltobababababaiilbpllmamamhnhphqlqlqliqltltltlByogogognininininhnophqlqlqlqlqlqlxsojonjnjnjiffoizaaciijijdxKbbsuiiiiiizzzziiloiqrpp',bold36:'acjpnxqbffjpcgcinnnnnnnnnnddqrqluqoqpnnsqbmqnwrunupnoqpyqpohihnmbkmkmkhmmablavmmmmgihmkskkkjdjqacloppdlgugjqgugfreebln9eeijwxwlqqqqqqxqnnnnbbbbsruuuuumtqqqqpnmkkkkkkxkkkkkaaaammmmmmmplmmmmkmkqkqkqkqkqkqkqkptsonknknknknksmsmsmsmqmuobababababaiimbqllnananhohqhrmrmrmirmumumumCzpgpgpgninininiohopqhqmqmqmqmqmqmyspkpokokokiggpiAbbciikjkdxLbbtviiiiiiAAAAiimpirrqq',bold37:'acjpoyqbffjqcgcjoooooooooodersrmvqpqqnotrbmqnxsvovqoprqzqqoijiomblnknlhnnbcmbwnmnngjimktlkkjdjraclpqqdlhvhjrgvggseebmo9feijwyxmqqqqqqyqnnnnbbbbssvvvvvnurrrrqonllllllykllllbbbbmnmmmmmqmmmmmknkqlqlqlqkqkqkqkquspnlnlnlnlnltntntntnrnvpbbbbbbbbbbjjmcqmmnbnbnipiqisnsnsnjsnvmvmvmEAqgqgqgojojojojpipqrirmrmrmrmrmrmztqkqokokokjggpjBbbcjjljkdyMccuwjjjjjjBBBBjjnqjssqq',bold38:'bckqozrcggkqcgcjoooooooooodertrmwrprrootscnroxswpvqppsrArqpijionclolomionbcnbxnnoohjinlulllkdkrbcmprqdmhwhksgwhgtffcnpaffjkxyymrrrrrrzroooocccctswwwwwnvssssqpnllllllylmmmmbbbbnnnnnnnqmnnnnlnlrlrlrlrlrlrlrlrvtpomomomomomtotototosnwqcbcbcbcbcbjjncrnnoboboipirisnsnsnjsnwnwnwnFBqhqhqhpjpjpjpjpipqsisnsnsnsnsnsnAuqlqplplpljggqjCbbdkklklezOccvwjjjjjjCCCCjjnqjstrr',bold40:'bdlrqBtcgglsdhdkqqqqqqqqqqeftutnysrtspqvtcospzuxqxsqrtsCssqjkjpocmpmpnjpobdobzooppikjomwmmmleltbdnrsseniyilthyihuffcoqagfklzAAnssssssAtppppccccvuxxxxxowttttsqpmmmmmmAmnnnnbbbbooooooosnoooompmsmsmsmtmtmtmtmswvrpnpnpnpnpnvpvpvpvptoyrcbcbcbcbcbkkodsoopbpbpjrjtjuououokuoxoxoxoHDsisisiqkqkqkqkrjrstjtotototototoCwsmsqmqmqmkhhrkEccdllmlmeBQddwykkkkkkEEEEkkoskuutt',bold43:'cemtsEvdiinuejemssssssssssfgvxvpAvtvursxvdqvrCwAsAustwuEvuslmlrqdornrokrqceqcBqqrrjmlqnyooomfmvceptuufpjAkmvjAjixggdqsbhglmCDDpvvvvvvDvrrrrddddxwAAAAAqzwwwwusqooooooDnooooccccqqqqqqqupqqqqorovovovovnvnvnvnuzxtrororororoxrxrxrxrvqAtdcdcdcdcdcmmqevqqrcrcrltkvkwqwqwqmwqAqAqAqKGujujujsmsmsmsmtltuvlwqwqwqwqwqwqEyuousososomjjtmHddemmonofEUeezBmmmmmmHHHHmmqumwxvv',bold45:'cfovtGweiiovejenttttttttttghwywqCwuwwttzxerwsEyBtBvtuxvGwvtmnmtrepsosqlssderdDsrssknmroApppngnwcfquwvgqkCknxjCkjyhhertcihmnDFEqwwwwwwFwtttteeeeyyBBBBBsAxxxxvtsppppppFoqqqqddddrsrrrrrvqrrrrpspwpwpwpwowowowowByutqtqtqtqtqzszszszsxsCvededededednnrewrrsdsdsmulwlysysysnysBrBrBrMIvkvkvktntntntnumuvxmxrxrxrxrxrxrGAvpvtptptpnjjvnJddfnnpopgGXeeACnnnnnnJJJJnnsvnyyww',bold48:'dgpxvJyfkkpxflfovvvvvvvvvvhiyAysEywyyuvBzftyuGAEvExvwzyJyxvnonvtfruqurnutefteGttuulontqCrqqphpzdgswyxhrmEmpzlElkAiifsvcjinpGIHsyyyyyyIyuuuuffffBAEEEEEtDzzzzxvtrrrrrrIqrrrreeeetttttttxsttttquqyryryryqyqyqyqyDBwurururururBuBuBuBuztExfefefefefeootfyttueueunwnynAtAtAtoAtEtEtEtPLxlxlxlvovovovownwxznztztztztztztJCxqxvqvqvqollxoMeegpprpqhJ~ffDFooooooMMMMootxoAAyy',bold51:'ehrzxLAgllrzgmgqxxxxxxxxxxijBDBuHAyAAwxDBgvAwJCGxGzxyBAMAzxpqpwvgswswtowvfgufIvvwwnqpvsEsssqiqBehtyAzitnHnqBmHnmDkkguxdkkpqJKKuAAAAAAKAwwwwggggDCGGGGGvFBBBBzxvssssssKsttttffffvvvvvvvzuvvvvswsAsAsAsAsAsAsAsAFDywtwtwtwtwtDwDwDwDwBvHzgfgfgfgfgfqqvgAuuwfwfwpyoAoCvCvCvqCvGvGvGvTOznznznxqxqxqxqypyzBpBvBvBvBvBvBvMEzszxsxsxsqmmzqPffhqqsrsiL~ggFIqqqqqqPPPPqqvzqCDAA',hint16:'456b9db4668c4758aaaaaaaaaa66bcbadaaab99bb5899dbbaca9abaeaaa888a94998988995685d999978898c889868b458aaa687dacb7d76c6649a576acdddaaaaaaada99995545cbbbbbb9cbbbbaaa999999e8888855459999999c99999898a9a9a9a8a8a8a8bbca9898989898b9b9b9b9b9da5555555555da8598895959797a7b9b9b9bb9b9b9b9dfa7a7a798989898a8a8a8b9b9b9b9b9b9eca8aa9a9a974798f444777997gh66begcgcgcgggggg9cecccc',hint18:'567cafc4779d5859bbbbbbbbbb77cecbfcbbcbacc6abafcdbdbabccgbbb898ba4aa9a99aa6696eaaaa899a9e99a969c569bcb698fbdc8f87e774ab577bdfffbccccccebbbbb5556dcdddddadccccbbbaaaaaag999995556aaaaaaadaaaaa9a9cacacab9b9b9b9cddcb9b9b9b9b9cacacacacaec6666656666fb96b99a5a5b8b8c8cacacaccadadadafhb8b8b8a9a9a9a9b9b9c9cacacacacacageb9bbababa848a9h555888aa8ij66cgidididiiiiiiadfdeee',hint20:'568ebge577af696acccccccccc77dfdcgdccdcbee6bccgeececbdddhccc9a9cb5bcacaabb67a6gbbbb9aabafaaba7ad56acdc7a9gded9g98f885bd688degggcddddddgccccc6656feeeeeeceddddcccbbbbbbhaaaaa6656bbbbbbbfbbbbbabadbdbdbcacacacadefdcacacacacaebebebebebgd6666666666gcb6caac6c6c9c9d9ebebebdebebebebhic9c9c9babababadadadadbdbdbdbdbdbhfcaccbcbcb959b9j556999bb9kl77ehkfkfkfkkkkkkcfhffff',hint21:'678eche588bf6a6adddddddddd88egedhdddeccee7bcchefdfdcdedidddaaadc5bcacbbcc77b7gcccc9abcbgbbbb7be67bded7b9hdfeaha8g885cd698dfhhhdddddddhdcccc6667fefffffcfeeeeddcbbbbbbiabbbb6656cccccccfcccccbcbdbdbebdadadadaeffecbcbcbcbcbecececececgd7676667677hdb7cbbc6c6c9c9d9ecececeecfcfcfcijd9d9d9cacacacadbdbebececececebecigdbddbdbdb95acak666999ccalm77eilflflfllllllcfigggg',hint22:'679fcif588bg6a6beeeeeeeeee88fhfeieddeddff7cddifgdgdceeejddeabadc5cdbdcbcd78c7hccddabbcchbbcb8bf67beee8baiegeaia9h885ce698egiiideeeeeeiddddd6667gfgggggdgeeeedddccccccjbcccc6667cccccccgcccccbdbecececdbdbdbdbeggedcdcdcdcdcfcfcfcfcfdhe7777777777idc7dcbd6d6dadaeafcfcfcffcgcgcgcikdadad9cbcbcbcbebebebececececececjhdbdececec95acal666aaacdamn88fjmgmgmgmmmmmmdgjghhh',hint24:'68agekh699ci7b7cffffffffff99gigfkfefgeegg8deekghehfdfgflfffbcbed6decedcee79d7jedeebccddicddc8cg68cfgf8cbkfhgbkbai995ef7a9fhkkkeffffffjfeeee7768hghhhhhehggggffeddddddlcdddd7767dedddddiedddddedfdfdgdfcfcfcfcghhgedededededgegegegegejf8787778787kfd8edce7e7ebebfbgegegeggehdhdhdkmfbfbfadcdcdcdcfcfcfcgdgdgdgdgdgdlifdffdfdfda6bdbn667aabdebop88gloioioiooooooeikiiii',hint26:'78aifli699dj7c7cgggggggggg99hkhglhgghffii8efflijgjgeghhmgggcccgf6efdfedff89e8kfeffcddfekdeed9di78dghg9eclgjhclcakaa6fg7bagjlllghhhhhhlgffff8878jijjjjjfjhhhhggfeeeeeemdeeee8878ffeeeeejfffffefehehehegdgdgdgdhjjhfefefefefeifififififkh8888888888lge8fedf7f7fcfbhbifififhifjejejemogcgcgbededededgdgdhdhfhfhfhfhehfmkgeggegegeb6cecp777bbcefcqr99inqjqjqjqqqqqqfjmjkkk',hint27:'79bifmj6aaek8d8dhhhhhhhhhhaaikihmhghigfji9eggmjjgkgfhihngghdddgf6egdgeeff8ae8lffggcdefeleeee9ei79ehih9ecmhjidmdbkaa6fh8bahjmmmghhhhhhmhgggg8879kjjjjjjgkiiiigggeeeeeendeeee8878fffffffkfffffefeheheiehdhdhdhdijkigegegegegejfjfjfjfiflh8898889898mge9geeg8g8gcgchcjfjfjfijfjfjfjfnpgcgcgcfdfdfdfdheheheififififieifnlgegheheheb7cfdq778cccfgcrs99inrkrkrkrrrrrrgknkkkk',hint28:'89bjgnj7aael8d8dhhhhhhhhhhaajljhnihhiggjj9fggnjkhkhfiiiohhhdddhg7fgegfegg9af9mggggdeegfmeffeaej89ehihafcnikidndblbb6gi8bbiknnnhiiiiiimhgggg8879kjkkkkkgkiiiihhhffffffoeffff8879ggggggglgggggfgfifififheheheheikkigfgfgfgfgfjgjgjgjgjgmi9999989999nhf9gffg8g8gcgcicjgjgjgijgkgkgkgnqhdhdhcfefefefeieieieigigigigifigomhfhhfhfhfc7dgdq778ccdggdstaajoskskskssssssglollll',hint29:'89bkgok7bbfl8e8eiiiiiiiiiibajmjiojhijhhkk9fhhoklhligijjpiiieeehg7fhehffgh9af9ngghhdefgfmffgfafk89fijiafdoiljeoebmbb7gi8cbilooohjjjjjjnihhhh8889lklllllhljjjjiihffffffpeffff9989ggggggglgggggfhfjfjfjfieieieiejlljhfhfhfhfhfkgkgkgkgkhnj9999999999oif9hffh8h8hdhdjdkgkgkgjkglglglgorididicgegegegeififjfjgjgjgjgjfjgpmifiigigigc7dger888dddghdtuaakptltltltttttthlpmmmm',hint30:'8ackhpl7bbfm8e9ejjjjjjjjjjbbknkjpjiikihlk9gihollimihjkjqiiieeeih7ghfhgfhh9bg9ohhhheffhgnfggfafk8afijjagdojmkeoecnbb7hj9cbjmpppijjjjjjoiiiii998amllllllhmkkkkiiiggggggqfgggg9989hhhhhhhmhhhhhghgjgjgkgififififklmkigigigigiglhlhlhlhkhoj999999a999pigaiggh8h9ididjdlhlhlhklhlhlhlhpsieieidhfhfhfhfjfjgjfkhkhkhkhkgkhqnigiigigigd7ehes888dddhheuvbblqumumumuuuuuuhmpmnnn',hint32:'9admiqm7ccgn9f9fkkkkkkkkkkcclolkqkjkljimmahjjqmnjnjiklkskkkfffji8hjgjhgiiabhapiiiieggihpghhgbgm9agklkbheqknlfqfdocc7ik9dcknqqqjkkkkkkpkjjjj999anmnnnnninllllkkjhhhhhhsghhhh998aiiiiiiiniiiiihihkhkhlhkgkgkgkglnnljhjhjhjhjhmimimimimiplaaaaaaaaaaqjhajhhj9j9jejelemimimilminininirtjejejeigigigigkgkhlglililililhlispkhkkhkhkhe8fifu889eeeiifwxbbmswnwnwnwwwwwwinroooo',hint34:'9bdnjsn8cchp9gagllllllllllccnqnlsmklmkjnnbikksnokpljmmmtlllgggkj8ikhkihjjbcibrjjkkfhhjiqhiihchn9bhlmlcifslomgsgdqdd8jlaedlossslmmmmmmrlkkkkaa9bpnoooookpmmmmllkiiiiiithiiiiaa9ajjjjjjjpjjjjjijimimimilhlhlhlhmopmkikikikikinjnjnjnjnjrmbababababbslibkiikakakfkfmfnjnjnjmnjojojojsvlflflfjhjhjhjhmhmimhmjmjmjmjmimjtqlillililie8gjgw999fffjkgyzccntypypypyyyyyykptpqqq',hint35:'9beokto8ddiqagahmmmmmmmmmmddnqnmtmllnlkoobjlktoplpljmnmullmghglk8jkhkiikkbcibrkjkkghikiriijicio9bilnmcigtmpngtgeqdd8kmaedmptttlmmmmmmslllllaa9bpopppppkpnnnnllljjjjjjuhiiiiaa9bkkjjjjjqkkkkkikimjmjnjlhlhlhlhnppnlililililiokokokokokrmbbbbbbbbbbtlibliikakalglfmfokokoknokpjpjpjtwlglglfjhjhjhjhmimininknknknknjnkurlilmjmjmjf9gjhx99affgjkgzAccouzqzqzqzzzzzzkquqqqq',hint36:'aceokup8ddiqahahmmmmmmmmmmddoromunmmollpobjlltpqmqmknonvmmmhhhmk9jliljiklbdjbskkllgiikjsijjjcjoacimnmcjgtnqohtheree8knafenquuumnnnnnntmllllaaabqpqqqqqlqoooommljjjjjjvijjjjbb9bkkkkkkkqkkkkkjljnjnjnjmimimimioqqnljljljljljpkpkpkpkolsnbbbbbbbbbbtmjcljjlalalglgngpkpkpkopkqkqkqkuxmgmgmfkikikikininjniokokokokojokvsmjmmjmjmjf9gkhy99agggklgABddpvAqAqAqAAAAAAlqurrrr',hint37:'acfpluq9ddjrahbinnnnnnnnnnddpspnuomnomlppckmmupqmrmknoownnnhihml9kliljjllbdjbtllllhijljsjjkjdjpacjnondjgunrohuhfsee8lnbfenruuumooooootnmmmmbbacrpqqqqqlroooonnmkkkkkkwijjjjbbablllllllrllllljljokokokninininioqromjmjmjmjmjplplplplpltocbcbbbcbcbunkcmjjmamamgmgogplplploplqlqlqlvymhmhmgkikikikinjnjojololololokolwsnjnnknknkg9hlhzaaagghllhBCddpwBrBrBrBBBBBBlrvssss',hint38:'acfqlvq9eejsbibiooooooooooeeptpovonnpmmqqckmmvqrnrnlopoxnnniiinl9kmjmkjlmcdkcullmmhjjlktjkkkdkqacjnpodkhvorpiviftee9lobgeorvvvnoooooounmmmmbbacsqrrrrrmsppppnnnkkkkkkxjkkkkbbaclllllllsmllllkmkokokpknjnjnjnjprspmkmkmkmkmkqlqlqlqlqmuocccccbccccvnkcmkkmbmbmhmhohqlqlqlpqlrlrlrlwznhnhngljljljljojokojplplplplpkplxtnknnknknkg9hliAaabhhhlmhCEddqxCsCsCsCCCCCCmswsttt',hint40:'bdgrnxs9ffktbjbjppppppppppferurpxqopqnnrrdlnnxrtotompqqzoopjjjomalnknlknncelcvnmnnikkmlvklllelrbdkpqpelixptqjxjguff9npbgfptxxxoqqqqqqwpnnnnccbdtrtttttntqqqqooollllllzkllllccacmnmmmmmtnmmmmlnlqlqlqlpkpkpkpkqttqnlnlnlnlnlrnrnrnrnrnvqdcdcccdcdcxoldnllnbnbniniqhrnrnrnqrntmtmtmxBoioiohmkmkmkmkpkplqkqmqmqmqmqlqmzvoloplplplhaimjCbbbhhimniEGeerzEtEtEtEEEEEEntyuuuu',hint43:'cehtozuaggmwckclrrrrrrrrrrggtwtrzrqqspputenppzuvqvqorsrBqqqklkqoanplpnmopdfmdyooppjlmomxmmnmfmtcemqsrfmjzrvskzkhwggaorcigrvzzzqrrrrrryqppppccbevuvvvvvpvssssqqqnnnnnnBlnnnnddbdooooooowooooompmrnrnsnqlqlqlqlsvvspnpnpnpnpnuouououotpysededddededzqnepmmpcpcpjpjsjuououosuovovovoADqjqjqiololololrmrmsmsososososnsoBxqmqqnqnqnibkokFbbcjjjopkHJfftBHvHvHvHHHHHHpwAwwww',hint45:'ceivpBvbggnxdldmssssssssssgguyusBtrsuqqvueoqqBvwrwrptutDrrslmlrpboqmqonpqegoezppqqkmnpoznoonfnucenstsfnkBswulBliyhhapsdihswBBBrttttttAsqqqqddcexvwwwwwqxuuuurrrooooooDmooooddcepppppppxpppppoqotototosmsmsmsmuwxtqoqoqoqoqovpvpvpvpuqzteeeeeeeeeeBrofqonqdqdqkqktkvpvpvpuvpwpwpwpCFrkrkrjpmpmpmpmtntntnupupupupuoupDzrorsososojblplHccdkkkpqlJLggvDJxJxJxJJJJJJqxCxyyy',hint48:'dfjxrDxbhhpzdmenuuuuuuuuuuhhwAwuEvttwsrxwfpssDxytztruvvFttunnntrbqsosporrfhpfCrrssmoorpBopqphpwdfotvuhplDuzvmDmjAiibruekiuzDDDtvvvvvvCtsssseedfzxyyyyyszvvvvtttqqqqqqFoppppeecfrrrrrrrzrrrrrpspvqvqvqtotototowyzvspspspspspxrxrxrxrwrCvfffffeffffDtpgsppseseslslvlxrxrxrwxryryryrEItmtmtlrorororououpvpvrvrvrvrvqvrFBtptuququqkcmrnJdddllmrsmMOhhxGMzMzMzMMMMMMszFAAAA',hint51:'egkztGzcjjqBeoeowwwwwwwwwwjiyCywGxvvyutzygruuGzAvBvswxxIvvvooovtcrtptrqttgirgEtsttnpqtrDqrrqiqyegqvxwirnGwBxoGokCjjbtweljwBGGGvxxxxxxFvuuuuffegBzAAAAAtBxxxxvvurrrrrrIprrrrffdgttsssssBtttttrtrxrxrxrvpvpvpvpyABxurururururztztztztytExgggggfggggGvrgurqueueunumxmztztztyztAsAsAsHLvnvnvmspspspspwqwqxqxtxtxtxtxrxtIDvrvvrvrvrmdnsoMddemmnstnPRiizIPBPBPBPPPPPPtBHCCCC',reg16:'458bafb5778b5758aaaaaaaaaa66ccc9dbbbbaacc5abaecdadbabcbfbbb888aa59a9a97aa4594eaaaa788a9d999868b459bbb697e78c7e77c6659a46688eee9bbbbbbfbaaaa5555ccdddddadccccbaa999999f999994444aaaaaaab9aaaa9a9b9b9b9b9b9b9b9bdcba9a9a9a9a9cacacacacadb545454545488a5b99a4a4a7b7b7cacaca8cadadadahgb7b7b7a8a8a8a8b8bbc8cacacacacacafdb9bb9b9b9877b8g555889896fl55de888888gggg88ab8ccbb',reg18:'569cchd5779d6869cccccccccc67dedafdcddbced5bdbgefcfcccddhdcc999bb5ababa8bb56b5gbbbb899baeaaa969d56acdc6a8f89d8f88e775bb47799gggaddddddgdbbbb5555eefffffbeddddccbaaaaaagaaaaa5555bbbbbbbdabbbbabadadadadadadadadeecbababababaebebebebdbfc555555555599b6dbbb5b5b8c8d8ebebeb9ebfbfbfbjic8c8c8c9c9c9c9c9ccd9dbdbdbdbdbdbhecaccacaca988c9i55699a9a6gn55ff999999iiii99bd9eedd',reg20:'66aedie688ae696adddddddddd77efechedeeddgf6cedifhdheddfejeedaaadc6bcbcb9cc66c6hcccc9aacbgbbba7ae66bdee7b9h9af9h98f886cd588aahiiceeeeeeiedddd6666ffhhhhhcgffffedcbbbbbbibbbbb6666cccccccecccccbcbebebebebebebebegfddbdbdbdbdbgcgcgcgcfche6666666666aac6eccd6d6d9d9e9fcfcfcafchchchclke9e9e9dadadadadadef9fcfcfcfcfcfcjgebedbdbdba99eak667aabab7iq66ghaaaaaakkkkaaceaffee',reg21:'67bedjf699bf797adddddddddd78fgfcifeffddgf6dfdigieheeeffkfeeaaadd6cdbdcadd67c6idddd9aadbgcbbb7bf67cefe7c9i9af9i99g886cd588aaijjcffffffjfdddd6666ggiiiiidhffffeedccccccjbcccc6666dddddddfcddddbdbfcfcfcfbfbfbfbfhgedcdcdcdcdcgdgdgdgdfdie6666666666bbd7fccd6d6daeafagdgdgdbgdidididmle9e9e9eaeaeaeaeaeefafdfdfdfdfdfdkgebeebebebb99ebl667aacbb7jr66hibbbbbbllllbbdfbggff',reg22:'67bfekg799cf797beeeeeeeeee88ghgdjgfggeehg7dgejhieifefgflgfebbbed7cececaed67d6jddeeabbdchcccb8bg67dfff8cajabg9ja9h887de598bbjkkdggggggkgeeee7777hhiiiiidiggggfedcccccckccccc6666dddddddfdddddcdcgcgcgcgcgcgcgcgihfececececechehehehegdif7676767676bbd7gdde6e6eafagahdhdhdbhdidididnmfafafaebebebebfbffgagdgdgdgdgdgdlhfcfecececb99fbm667bbcbc8ks77ijbbbbbbmmmmbbdfbhhgg',reg24:'78cgfmh7aadh8a8cffffffffff89hihekhghhffji7fhflikfkhggihmhggbcbfe7dfdfebff77e7lfeffacbedjdddc8ch78eghg8ebkbciakbai997ef699cclmlehhhhhhmhffff7777iikkkkkfjiiiigffddddddmdeeee7777efeeeeeheeeeedfdhdhdhdhdhdhdhdhjigfefefefefejfjfjfjfifkg7777777777ccf7heef7f7fbgbhbifififcifkekekeqohahahagcgcgcgcgbggibieieieieieiemjgdggdgdgdcaagco778ccdcd8mv77jlccccccooooccfhciihh',reg26:'78dihoi8bbei8b8dhhhhhhhhhh9ajkjfmihjighkj8gignkmhmihhjiojihcdcgg8egegfcgg78f7nggggbdcgekeeed9dj78fhii9fbmcdjbmbbkaa8fh6aaddnnnfiiiiiiojgggg8888kkmmmmmgljjjjihgeeeeeeoeffff7777gggggggifggggegeieieiejejejejeilkhgfgfgfgfgfkgkgkgkgjgmi8787878787ddg8iffg7g7gchcjckgkgkgdkgmgmgmgsqibibibhdhdhdhdhchijcjgjgjgjgjgjgokieihehehedbbidq779ddeee9oy88lmddddddqqqqddgidkkjj',reg27:'89eihpj8bbej9c9dhhhhhhhhhh9aklkgnjijjhhlk8gjhoknhmjhikjpjjidddhg8fhfhfdhg88g8ngghhcddgflfffe9ej89fijj9fcncdkcncblaa8gh7baddnoogjjjjjjpjhhhh8888lknnnnngmkkkkjhgffffffpfffff8888gggggggjgggggfhfjfjfjfjfjfjfjfjllihfhfhfhfhflhlhlhlhkgni8888888888eeg8jggh8h8hdicjckgkgkgekgngngngtrjcjcjchdhdhdhdidiikdkgkgkgkgkgkgpljfjifififeccier889ddfef9pz88mneeeeeerrrreegjekljj',reg28:'89ejiqk8bbfk9c9eiiiiiiiiiiaakmkgokjkkiimk8hkiplninjijljqkjidedih8fhfhgdhh89h8ohhhhcedhfmgffeaek89gjkjagcodelcoccmbb8gi7bbeeoppgkkkkkkqkiiii8888llnnnnnhnlllljihffffffpfgggg8888hhhhhhhkghhhhfhfkfkfkfkfkfkfkfkmljigigigigigmhmhmhmhkhnj8888888888eeh9khhi8i8idjdkdlhlhlhelhnhnhnhusjcjcjcieieieiejdjjkdlhlhlhlhlhlhqmjfjifififeccjes889eefffaqA99noeeeeeesssseehkelmkk',reg29:'89fkjrl9ccfk9c9ejjjjjjjjjjablmlhokjllijml9ikiqmojokjjlkrlkjeeeih9gigigeii89h8pihiideehgngggfafl89hjkkagdpdelcpdcmbb9hi7bbeepqqhkkkkkkqliiii9999mmoooooinllllkjiggggggqggggg8888hihhhhhkhhhhhgigkgkgkglglglglglnmjigigigigigmimimimiliok9898989898ffi9khhi8i8iejdldmimimifmiohohohvskdkdkdjejejejejejklelhlhlhlhlhlhrnkgkjgjgjgfcckft88aeegfgarC99npffffffttttffikfmmll',reg30:'8afkjsl9ccgladafjjjjjjjjjjbbmnmhplklljjnm9iljqnpjpljkmlsllkefeji9higiheii89i8qiiiidfeigohggfafm8ahkllahdpefmdpddnbb9ij7cbffqrrhllllllrljjjj9999nnpppppiommmmljihhhhhhrghhhh8888iiiiiiilhiiiigiglhlhlhlglglglglonkjhjhjhjhjhninininimipk9898989898ffi9liij8j8jekelenininifnipipipiwtldldldjfjfjfjfkekkmemimimimimimisolglkgkgkgfddkfu99affgggarD99oqffffffuuuuffilfnnmm',reg32:'9agmltnaddhmaeagkkkkkkkkkkbcnpnirnlnnkkpnajnksorlqmllnmunmlfgfkjaikhkifkj9aj9sjjkkegfjhpihhgbgn9aimmmbieregnereepccajk8dcggstsinnnnnntnkkkkaaaaoorrrrrjqnnnnmlkiiiiiithiiii9999jjjjjjjmjjjjjhkhninininhnhnhnhnpolkikikikikipkpkpkpknjrma9a9a9a9a9ggjanjjk9k9kflfnfojojojgojrjrjrjyvmememelglglglglflmnfnjnjnjnjnjnjupmhmlhlhlhgeemgw99bggihhbtFaaqrggggggwwwwggjmgopnn',reg34:'abhnmvoaeeiobfbhmmmmmmmmmmcdpqpktonoommqpalomuqsmsnmnpowonmghglkajliljgllabkaulkllfhgkirjijhchoabjnoncjftfhpftfeqddakm8ddhhuvukoooooovommmmaaaaqqssssslrppppnmljjjjjjvijjjjaaaaklkkkkkokkkkkiliojojojoioioioiorqnmjmjmjmjmjqlqlqlqlplsnaaaaaaaaaahhlbokkmamalgngogqlqlqlhqlskskskAxnfnfnfmhmhmhmhngnnpgpkpkpkpkpkpkwrninmjmjmjhffnhyaabhhjiicvIaasthhhhhhyyyyhhlohqqoo',reg35:'abiomwpbeeiobfbhmmmmmmmmmmcdprpktpnppmmrqblpmvqtntonnqoxponhhhmlajmjmkgmlablaullmmfhhljrjjjicipabkopockfughqfuffrddblm9edhhuvvkppppppwpmmmmbbbbrqtttttlsqqqqonljjjjjjwjkkkkaaaallllllloklllljljpjpjpjpjpjpjpjpsrnmkmkmkmkmkrmrmrmrmqltobababababaiilbpllmamamgngpgqlqlqliqltltltlByofofofnhnhnhnhnhnoqhqlqlqlqlqlqlxrojonjnjnjiffoizaachhjijcwJbbsuiiiiiizzzziiloiqrpp',reg36:'abionxqbffjpbfbinnnnnnnnnnddqsqlupoqpnnsqbmpnwrunupnoqpyqpohihnmbkmjmkhmmablavmmmmgihmjskkkidiqabloppdkgugiqfugfseebln9eeiivwwlppppppxqnnnnbbbbsruuuuumtqqqqpnmkkkkkkxjkkkkaaaammmmmmmplmmmmkmkpkpkpkqjqjqjqjptsonknknknknksmsmsmsmqmuobababababaiimbpllnananhohqhrmrmrmirmumumumCzpgpgpgninininiohopqhqmqmqmqmqmqmyspkpokokokiffoiAaaciikjkcxLbbtviiiiiiAAAAiimpirsqq',reg37:'acjpoyqbffjqcgcioooooooooodersrlvqpqqnotrbmqnxsvovqoprqzqpoiiinmbknknlhnnabmawnmnngiimktlkkjdjraclpqpdlgvhirgvggseebmo9feiiwxxlqqqqqqyqnnnnbbbbssvvvvvnurrrrponkkkkkkykllllaaaamnmmmmmqlmmmmknkqkqkqkqkqkqkqkqtspnlnlnlnlnltntntntnrnvpbababababajjmbqmmnananhphqhsnsnsnjsnvmvmvmDAqgqgqgoioioioipipprirmrmrmrmrmrmztpkpokokokjggpjBbbciikjkdyMbbuwjjjjjjBBBBjjnqjssrr',reg38:'bcjqozrbggkrcgcjoooooooooodestsmwrprrootsbnroxtwpvqppsqArqpijionblnlnminnbcmbxnnnnhjinkullljdjrbcmqrqdlhwhjsgwhgteebmo9feijxyymrrrrrrzroooobbbbttwwwwwnvssssqpnllllllzlmmmmbbbbnnnnnnnrmnnnnlnlrlrlrlrlrlrlrlrutpomomomomomtntntntnsnwqbbbbbbbbbbjjncrmmoboboiphritntntnjtnwnwnwnEBqhqhqhpjpjpjpjpipqsisnsnsnsnsnsnAuqlqplplpljggqjCbbdjjlkldzNccvxjjjjjjCCCCjjnrjttrr',reg40:'bdkrqBscgglsdhdkqqqqqqqqqqeftvtnysrtspqvtcospzuxqxsqrtsBsrqjkjpocmpmpnjpobcobzoopphkjomvmmmkektbdnrsreniyikthyihvffcnpagfjkzAAnssssssAtppppccccvuxxxxxowttttrqommmmmmAmnnnnbbbbooooooosnoooompmsmsmsmtmtmtmtmswvrpnpnpnpnpnvpvpvpvptoxrcbcbcbcbcbkkocsoopbpbpjrisiuououokuoxoxoxoHDshshshqkqkqkqkrjrrtjtotototototoBvrmrqmqmqmkhhrkEbbdkkmlmeBQccwykkkkkkEEEEkkoskuvtt',reg43:'cemtsEvdiinueielssssssssssfgvxvpAutvursxvdqurCwAsAustwuEvuslllrqdoqnqokqqcdpcBqqqqjllqnyonnmfmvceptuufojAjlwiAjixggdprbhgllBDCpuuuuuuDvrrrrddddxwAAAAAqzwwwwusqooooooDnooooccccqqqqqqqupqqqqnqnuououovnvnvnvnuyxtrororororoxqxqxqxqvqAtdcdcdcdcdcmmqdupprcrcrktkvkwqwqwqmwqAqAqAqKGujujujslslslsltlttvkwqwqwqwqwqwqEyunusnsnsnmiitmHccellomnfDUddzBmmmmmmHHHHmmqumwxvv',reg45:'denvtFweiiovejemttttttttttghxzxqCwuwwstzxerwsEyCtBvtuxvGwvummmsrdpsosplsrderdDrrsskmmrozpopngnwdequwvgpkCkmxjCkjzhheqtbihmmDEEqwwwwwwFwsssseeeeyyCCCCCrAxxxxvtrppppppFoppppddddrrrrrrrvqrrrrosowpwpwpwowowowowAyuspspspspspzszszszsxrCuededededednnrewrrsdsdslulwlyryryrnyrCrCrCrMIvkvkvktmtmtmtmumuvxlxrxrxrxrxrxrGzvovupupupnjjvnJddfmmpnofFWeeADnnnnnnJJJJnnrvnyzww',reg48:'dfpxvIyekkpyflfovvvvvvvvvvhizBzsEywyyuvBzftyuGAEvExvwzxJyxvnonuteruqurmutdfsdGttuulontqCrqqphpydfrwyxhrlFmozlFlkBiiesvcjinoGHHsyyyyyyIyuuuuffffBAEEEEEtDzzzzxvtrrrrrrIqrrrrddddtttttttysttttqtqyryryryqyqyqyqyCBwurururururBuBuBuBuztExfdfdfdfdfdootfyssududumwmymAtAtAtoAtEtEtEtPLxlxlxlvovovovownwxznztztztztztztJCxqxvqvqvqollxoMeegooqpqhI~ffDFooooooMMMMootyoAByy',reg51:'egqzxLAfllrAgmgpxxxxxxxxxxijBDBtHAyAAwxEBfvAwJCHxGzxyBAMAzxopowvfsvsvtovvegueIvvvvmpovrEsssqiqBegtyAzitmHnpBmHmmDjjfuwdkjppIKJtAAAAAAKAwwwwffffDCHHHHHvFBBBBzxvssssssKstttteeeevvvvvvvAtvvvvsvsAsAsAsAsAsAsAsAFDywtwtwtwtwtEvEvEvEvBvHzfefefefefeqqvgAuuwewewoynAoCvCvCvqCvHvHvHvSOzmzmzmxpxpxpxpyoyzBoBvBvBvBvBvBvMEzszxsxsxsqmmzqPeehppsqsiL~ggFIqqqqqqPPPPqqvAqCDBB'};
var INKT={hint22:\['acbbbbbcbbbcbccbbcccacbcbbdcbcccbbcbcccbccbccccbcbcbbcbbbbccbcbabbcbbbbbccaccccbcbcbbbbbbbcbdcbacbcbbdbcbcbbcbbbcbbbcbcbbccbbbbbbbbbbbbccccacaabcbbbbbbbccccbccbbbbbbbbbbbbac9abcbbbbbcbbbbbbcbbbbbbbbbbbbbbbcbbbcbcbcbcbcbbbbbbbbbccbb99aaa9aaccccbacccccccccccbbccccccbccbbbbbbbbcccccabbbbbbbbbbbbbbcbcbcbcbcbcbbbbbbcccccccaccaabcbbcbbcddbbcbbddedcdcccdccbcbcccc','afholrpehhkofieknjmmnmnmnnffnonmrnmmollnnfkmlqnpnqmlnnosmnmikimmekmjllkllefkeqllmljkjllqklkjfkoafkmnnfkirmonirjiphhflmehfmorrrmnnnnnnqmllllehhhpnpppppmpnnnnnnmkkkkkksjlllleghhlllllllomlllllmlnknkqmmjmjmjmjoqpollllllllllnlnlnlnlnlqnihhhhhggfeqlmimkklhleljlinjnlnlnlnnlplplplrtmjmjmilklklklknjnlnjnlnlnlnlnlnnsqnlnmkmkmkifikkveffijjllhtwggnrsntnunvvtuuumosoopp'],hint24:\['adcbbbbccbbccccbbdccacbcbbdcccccbbcbcccbcdbccccbcbcbbcbbbbcdbcbabbcbbbbbcdacdccbcbcbbcbbbbcbdcbadbcbbdbcbccbcbcbcbbbcbcbbccbbbbbbbbbbbbccccad9abcbbbbbbbccccbccbbbbbbbbbbbbad9abcbbbbbcbccccbcbbbbbbbbbbbbbbbcbbbcbcbcbcbcbbbbbbbbbccbb99aa99aaddddbaccccdcccdcdbbccccccbccbbbbbbbbcccccabbbbbbbbbbbbcbccccccccccccbbbbbccccccdaccaabccbcbccddbccbcddedcdccceccbcbcccc','afipmtqehhlqfjfkoknnononooggoqontpnnpmmpoflnmspqornmoopunonjljooflnkmmkmmfglfrmmnmjlkmmslmlkflpafknoofljtnpojtkiqiifmnfignqtttnpppppprnmmmmehhhrpqqqqqnqoooooonllllllukmmmmfhhhmmmmmmmqnmmmmmnmplplrnnknknknkprrpmmmmmmmmmmpmpmpmpmomsoiiiiiihhffrmnjnllmhmfmkmjokpmpmpmopmqmqmqmsvnjnjnjmlmkmlmkokomokomomomomomoousomonlnlnljgjllxfffjkjmmivyghotuovowowwuwwwnqtqqqq'],hint29:\['adcbcbcccbccccdbbdccadccbbeccddcbbcbcccbcdbccccbcbccccbbcbcdccbabbcbbbcbcdacdccbcbccbcbbcbccedcadbccbeccbdcccbcbdbbbcbdcbddbbbcbbbbbbbbccccad9bbcbbbbbbbccccbccbbbbbbbbbbbbad9abcbbbbbcbccccbcbbbbbbbbbbbbbbbcbbbcbcbcbcbcbbbbbbbbbccbb99a999abddddb9ccccdcccdcdbbccccccbccbbbbbbbbcccccacccccccccbcbccccccccccccccbbbbbccccccdaccaabccbccccedbcdcceeeededcdeccbcbdddd','agkspxufjjntglgnrmpqqqrqrqhhrtsqxsqqsppsrgnqpvsuqvqorrsyqrqlnkqqgoqmponopghogvoppplnmoovnonmgnsagnqrrgnlxqsrlxmktkkgoqgkhqtxxxqssssssvqppppfjjjusuuuuupurrrrrqqooooooymoooofjjjpoppppptpooooopososouqqmqmqmqmsvuspopopopopososososorpwrkkkjkkiiggvoqkqoopjpgpmplrmsososorsoupupupwzqlqlqlononononrmrornrorororororryvrorqnqnqnlhlooBggglmlopkADijrxzrzrArBBzABBptxtttt'],hint32:\['aecccbcccccdcddbbdddadccbbedcdddbbdbdddbdebddddbdbdcccbbcbcecdcabccbbbcbceaceccbcbccccbccbccedcaebccbecdbdccdbcbdccbcbdccddbbccbbbbbbbbddddae9bbdbbbbbbbccccbdccccccccbbbbbae9abcbbbbbdbccccbcbbcbcbcbbbbbbbbdbbbdbdbdbdbdbbbbbbbbbdcbb999999bbeeeeb9dccdedcdedebbdcdcdcbdcbbbbbbbbdcdcdaccccccccccccccccccccccccccbcbbbccccccdaddaacccbcccceebcdcceefededddfccbdbdddd','ahluqzwfkkpvhmgosnrrsrsssshisvtszusruqquthpsrytwsxsqstuAstrmolsshproqpoqqgipgxqrrqnooqqxpqpohouahortthpmzrusmznlvllhqsglirvzzzruuuuuuxrqqqqgkkkwtwwwwwrwtttttssppppppAoppppgkkjrqrrrrrvrqqqqqrqupupxsrorororouxwuqpqpqpqpqpuquququqtqyslllklljjhgxqslspprkrgrnrmtntqtqtqttqwrwrwryCsnsnsmqoqoqoqososqtotqtqtqtqtqttAxtqtrprprpmimppEghhmnmqqlCGjjtzBtCtDtEEBDEErvAvvvv']};
var ART={},ARTP={},ARTN=0,ARTDONE=0,ARTURLS=new Array(),ARTOK=false,FONTOK=false,ARTCB=null;
var FAM={reg:'GReg',bold:'GBold',hint:'GHint'};
var K4=4/3;
var G={s:1,ss:1,set:'1080',rw:1920,rh:1080,W:1920,H:1080,FW:1920,FH:1080,dx:0,dy:0,px0:0,py0:0,t:1,menu:0};
var NAVY='#26346e',WHITE='#ffffff',SOFT='#5a6aa6',INK='#1b2550',PALE='#d6e6ff';
var MC=document.createElement('canvas').getContext('2d');
var FMC={},INKC={};
function topic(p){ if(window.BYOND) BYOND.topic(p); }
function wsc(ctl,p){ if(window.BYOND) BYOND.winset(ctl,p); }
function dec(v){ try{ return decodeURIComponent(String(v).split('+').join(' ')); }catch(e){ return String(v); } }
function pyround(v){ var f=Math.floor(v), d=v-f; if(d>0.5) return f+1; if(d<0.5) return f; return (f%2===0)?f:f+1; }
function ptrunc(v){ return (v<0)?Math.ceil(v):Math.floor(v); }
function fdiv(a,b){ return Math.floor(a/b); }
function artStd(s){ s=s.split('-').join('+').split('_').join('/'); while(s.length%4) s+='='; return s; }
function artStart(n){ var i; for(i=0;i<ARTURLS.length;i++) URL.revokeObjectURL(ARTURLS\[i]); ARTURLS=new Array(); ART={}; ARTP={}; ARTN=+n; ARTDONE=0; ARTOK=false; FONTOK=false; if(ARTN===0){ ARTOK=true; FONTOK=true; artFire(); } }
function artBegin(id){ ARTP\[id]=new Array(); }
function artAdd(id,s){ if(!ARTP\[id]) ARTP\[id]=new Array(); ARTP\[id].push(s); }
function artBytes(id){ var b=atob(artStd(ARTP\[id].join(''))), n=b.length, u=new Uint8Array(n), i; for(i=0;i<n;i++) u\[i]=b.charCodeAt(i); delete ARTP\[id]; return u; }
function artEnd(id){
 var u=artBytes(id);
 if(id.indexOf('font_')===0){
  var role=id.substring(5), ff=new FontFace(FAM\[role]||role,u.buffer,{style:'normal',weight:'400'});
  ff.load().then(function(f){ document.fonts.add(f); ARTDONE++; artFire(); },function(){ ARTDONE++; artFire(); });
  return;
 }
 var url=URL.createObjectURL(new Blob(\[u],{type:'image/png'})), im=new Image();
 ARTURLS.push(url); im.src=url;
 im.decode().then(function(){ ART\[id]={url:url,im:im,w:im.naturalWidth,h:im.naturalHeight}; ARTDONE++; artFire(); },function(){ ARTDONE++; artFire(); });
}
function artDone(){ artFire(); }
function artFire(){ if(ARTDONE<ARTN) return; ARTOK=true; FONTOK=true; FMC={}; INKC={}; PREM={}; NINEC={}; if(ARTCB) ARTCB(); }
function setGeo(g){ var k; for(k in g) G\[k]=g\[k]; G.ss=(G.set==='1440')?K4:1; }
function sz(v){ return (G.set==='1440')?Math.round(v*K4):v; }
function fxa(x){ return Math.round(pyround(x+G.dx)*G.ss); }
function fya(y){ return Math.round(pyround(y+G.dy)*G.ss); }
function fpx(px){ return Math.max(1,Math.round(px*G.ss)); }
function fm(role,size){
 var k=role+size; if(FMC\[k]) return FMC\[k];
 MC.font=size+'px '+FAM\[role]; var m=MC.measureText('H');
 FMC\[k]={asc:m.fontBoundingBoxAscent,desc:m.fontBoundingBoxDescent,ca:m.actualBoundingBoxAscent,cd:m.actualBoundingBoxDescent};
 return FMC\[k];
}
var CHI=null;
function chIndex(){ if(CHI) return CHI; CHI={}; var i; for(i=0;i<MET_CH.length;i++) CHI\[MET_CH\[i]]=i; return CHI; }
function b62(c){ var k=c.charCodeAt(0); if(k>=48&&k<=57) return k-48; if(k>=97&&k<=122) return k-87; return k-29; }
function advOf(role,size,code){ var t=ADV\[role+size], i=chIndex()\[code]; if(t!==undefined&&i!==undefined&&t.charAt(i)!=='~') return b62(t.charAt(i)); MC.font=size+'px '+FAM\[role]; return MC.measureText(String.fromCharCode(code)).width; }
function twf(t,role,px,track){
 var size=fpx(px), w=0, i; t=String(t);
 for(i=0;i<t.length;i++) w+=advOf(role,size,t.charCodeAt(i));
 if(track) w+=track*G.ss*Math.max(0,t.length-1);
 return w;
}
function twb(t,role,px,track){ var size=fpx(px); MC.font=size+'px '+FAM\[role]; t=String(t); return MC.measureText(t).width+(track?track*G.ss*Math.max(0,t.length-1):0); }
function width(t,role,px,track){ return twf(t,role,px,track)/G.ss; }
function inkf(t,role,px){
 var size=fpx(px), k=role+size+'|'+t; if(INKC\[k]) return INKC\[k];
 var tb=INKT\[role+size], ci=chIndex(), n=t.length, i, ok=!!tb&&n>0, a=0;
 for(i=0;ok&&i<n;i++){ if(ci\[t.charCodeAt(i)]===undefined) ok=false; }
 if(ok&&(tb\[0].charAt(ci\[t.charCodeAt(0)])==='~'||tb\[1].charAt(ci\[t.charCodeAt(n-1)])==='~')) ok=false;
 if(ok){ for(i=0;i<n-1;i++) a+=advOf(role,size,t.charCodeAt(i)); INKC\[k]=\[b62(tb\[0].charAt(ci\[t.charCodeAt(0)]))-10,a+b62(tb\[1].charAt(ci\[t.charCodeAt(n-1)]))-10]; return INKC\[k]; }
 var pad=12, c=document.createElement('canvas'), x;
 MC.font=size+'px '+FAM\[role];
 c.width=Math.ceil(MC.measureText(t).width)+2*pad+12; c.height=size*2+2*pad;
 x=c.getContext('2d'); x.font=size+'px '+FAM\[role]; x.textBaseline='top'; x.fillStyle='#fff'; x.fillText(t,pad,pad);
 var d=x.getImageData(0,0,c.width,c.height).data, w=c.width, h=c.height, x0=-1, x1=-1, j;
 for(i=0;i<w;i++){ for(j=0;j<h;j++){ if(d\[(j*w+i)*4+3]>=100){ if(x0<0) x0=i; x1=i; break; } } }
 INKC\[k]=(x0<0)?\[0,0]:\[x0-pad,x1+1-pad];
 return INKC\[k];
}
function wrap(t,room,px,role){
 var lines=new Array(), cur='', words=String(t).split(' '), i, trial;
 for(i=0;i<words.length;i++){ trial=cur?(cur+' '+words\[i]):words\[i]; if(width(trial,role,px)>room&&cur){ lines.push(cur); cur=words\[i]; } else cur=trial; }
 if(cur) lines.push(cur);
 return lines;
}
function textLines(t,room,px,role){
 var out=new Array(), paras=String(t).split(String.fromCharCode(10)), i, j, w;
 for(i=0;i<paras.length;i++){ var p=paras\[i].trim(); if(!p){ out.push(''); continue; } w=wrap(p,room,px,role||'reg'); for(j=0;j<w.length;j++) out.push(w\[j]); }
 while(out.length&&!out\[out.length-1]) out.pop();
 return out;
}
function fitPx(t,role,px,room,floor){ while(px>floor&&width(t,role,px)>room) px-=2; return px; }
function el(tag,cls){ var d=document.createElement(tag); if(cls) d.className=cls; return d; }
function clear(n){ while(n.firstChild) n.removeChild(n.firstChild); }
function mkc(w,h){ var c=el('canvas','a'); c.width=Math.max(1,w); c.height=Math.max(1,h); return c; }
function raw(n){ var a=ART\[n]; return a?a.im:null; }
function lo(n){ return LO\[n]||\[1,1]; }
function cvRaw(n){ var im=raw(n), c; if(!im) return mkc(1,1); c=mkc(im.naturalWidth,im.naturalHeight); c.getContext('2d').drawImage(im,0,0); return c; }
function halvesC(im,w){
 var sw=im.naturalWidth, sh=im.naturalHeight, lw=Math.floor(w/2), c=mkc(w,sh), x=c.getContext('2d');
 x.drawImage(im,0,0,lw,sh,0,0,lw,sh); x.drawImage(im,sw-(w-lw),0,w-lw,sh,lw,0,w-lw,sh);
 return c;
}
function fitC(n,wr){ var im=raw(n); if(!im) return mkc(1,1); if(wr===lo(n)\[0]) return cvRaw(n); return halvesC(im,sz(wr)); }
function longerC(n,wr,a,b){
 var im=raw(n); if(!im) return mkc(1,1);
 if(wr<=lo(n)\[0]) return fitC(n,wr);
 var w=sz(wr), aa=sz(a), bb=sz(b), sw=im.naturalWidth, sh=im.naturalHeight, mid=Math.floor((aa+bb)/2), c=mkc(w,sh), x=c.getContext('2d'), i;
 x.drawImage(im,0,0,mid,sh,0,0,mid,sh);
 for(i=mid;i<mid+w-sw;i++) x.drawImage(im,mid,0,1,sh,i,0,1,sh);
 x.drawImage(im,mid,0,sw-mid,sh,mid+w-sw,0,sw-mid,sh);
 return c;
}
function tallC(n,hr,e){
 var im=raw(n); if(!im) return mkc(1,1);
 var th=sz(hr), ee=sz(e), sw=im.naturalWidth, sh=im.naturalHeight, cc=ee+Math.floor((sh-2*ee)/2), c=mkc(sw,th), x=c.getContext('2d'), i;
 x.drawImage(im,0,0,sw,cc,0,0,sw,cc);
 for(i=0;i<th-sh+1;i++) x.drawImage(im,0,cc,sw,1,0,cc+i,sw,1);
 x.drawImage(im,0,cc+1,sw,sh-cc-1,0,th-sh+cc+1,sw,sh-cc-1);
 return c;
}
function tintC(n,hex){
 var c=cvRaw(n), x=c.getContext('2d'), d=x.getImageData(0,0,c.width,c.height), a=d.data, r=parseInt(hex.substring(1,3),16), g=parseInt(hex.substring(3,5),16), b=parseInt(hex.substring(5,7),16), i, t;
 for(i=0;i<a.length;i+=4){ t=a\[i]*r+128; a\[i]=((t>>8)+t)>>8; t=a\[i+1]*g+128; a\[i+1]=((t>>8)+t)>>8; t=a\[i+2]*b+128; a\[i+2]=((t>>8)+t)>>8; }
 x.putImageData(d,0,0);
 return c;
}
function bicK(x){ var a=-0.5; x=Math.abs(x); if(x<1) return ((a+2)*x-(a+3))*x*x+1; if(x<2) return (((x-5)*x+8)*x-4)*a; return 0; }
function coeffs(inSize,outSize){
 var scale=inSize/outSize, fs=Math.max(scale,1), sup=2*fs, ss=1/fs, out=new Array(), xx, center, xmin, xmax, x, w, ww, k;
 for(xx=0;xx<outSize;xx++){
  center=(xx+0.5)*scale; ww=0; xmin=Math.trunc(center-sup+0.5); if(xmin<0) xmin=0; xmax=Math.trunc(center+sup+0.5); if(xmax>inSize) xmax=inSize; xmax-=xmin; k=new Array(xmax);
  for(x=0;x<xmax;x++){ w=bicK((x+xmin-center+0.5)*ss); k\[x]=w; ww+=w; }
  for(x=0;x<xmax;x++){ if(ww!==0) k\[x]/=ww; k\[x]=(k\[x]<0)?Math.trunc(k\[x]*4194304-0.5):Math.trunc(k\[x]*4194304+0.5); }
  out.push({m:xmin,k:k});
 }
 return out;
}
function clip8(v){ v=Math.floor(v/4194304); return (v<0)?0:((v>255)?255:v); }
function resampleH(src,sw,sh,dw){
 var cf=coeffs(sw,dw), out=new Uint8ClampedArray(dw*sh*4), y, x, i, c, s, o, k, m;
 for(y=0;y<sh;y++){ for(x=0;x<dw;x++){ k=cf\[x].k; m=cf\[x].m; for(c=0;c<4;c++){ s=2097152; for(i=0;i<k.length;i++) s+=src\[(y*sw+m+i)*4+c]*k\[i]; out\[(y*dw+x)*4+c]=clip8(s); } } }
 return out;
}
function resampleV(src,sw,sh,dh){
 var cf=coeffs(sh,dh), out=new Uint8ClampedArray(sw*dh*4), y, x, i, c, s, k, m;
 for(y=0;y<dh;y++){ k=cf\[y].k; m=cf\[y].m; for(x=0;x<sw;x++){ for(c=0;c<4;c++){ s=2097152; for(i=0;i<k.length;i++) s+=src\[((m+i)*sw+x)*4+c]*k\[i]; out\[(y*sw+x)*4+c]=clip8(s); } } }
 return out;
}
function uniform(a){ var i; for(i=4;i<a.length;i+=4){ if(a\[i]!==a\[0]||a\[i+1]!==a\[1]||a\[i+2]!==a\[2]||a\[i+3]!==a\[3]) return false; } return true; }
function pilStretch(a,sw,sh,dw,dh){
 if(sw===dw&&sh===dh) return a;
 if(uniform(a)){ var o=new Uint8ClampedArray(dw*dh*4), i; for(i=0;i<o.length;i+=4){ o\[i]=a\[0]; o\[i+1]=a\[1]; o\[i+2]=a\[2]; o\[i+3]=a\[3]; } return o; }
 var t=a, w=sw;
 if(dw!==sw){ t=resampleH(t,sw,sh,dw); w=dw; }
 if(dh!==sh) t=resampleV(t,w,sh,dh);
 return t;
}
function premul(d){ var o=new Uint8ClampedArray(d.length), i, a, t; for(i=0;i<d.length;i+=4){ a=d\[i+3]; t=d\[i]*a+128; o\[i]=((t>>8)+t)>>8; t=d\[i+1]*a+128; o\[i+1]=((t>>8)+t)>>8; t=d\[i+2]*a+128; o\[i+2]=((t>>8)+t)>>8; o\[i+3]=a; } return o; }
function unpremul(d){ var i, a; for(i=0;i<d.length;i+=4){ a=d\[i+3]; if(a!==255&&a!==0){ d\[i]=Math.min(255,Math.floor(255*d\[i]/a)); d\[i+1]=Math.min(255,Math.floor(255*d\[i+1]/a)); d\[i+2]=Math.min(255,Math.floor(255*d\[i+2]/a)); } } return d; }
var PREM={};
function premOf(n){ if(PREM\[n]) return PREM\[n]; var c=cvRaw(n); PREM\[n]={w:c.width,h:c.height,d:premul(c.getContext('2d').getImageData(0,0,c.width,c.height).data)}; return PREM\[n]; }
function cropA(src,sw,x0,y0,w,h){ var o=new Uint8ClampedArray(Math.max(0,w*h*4)), y; for(y=0;y<h;y++) o.set(src.subarray(((y0+y)*sw+x0)*4,((y0+y)*sw+x0+w)*4),y*w*4); return o; }
var NINEC={};
function nineD(n,wr,hr,l,t,r,b){
 var W=sz(wr), H=sz(hr), key=n+'|'+W+'|'+H+'|'+G.set, c=mkc(W,H);
 if(!ART\[n]) return c;
 if(!NINEC\[key]){
  var P=premOf(n), sw=P.w, sh=P.h, L=sz(l), T=sz(t), R=sz(r), B=sz(b), out=new Uint8ClampedArray(W*H*4), xs=\[\[0,L,0,L],\[L,sw-R,L,W-R],\[sw-R,sw,W-R,W]], ys=\[\[0,T,0,T],\[T,sh-B,T,H-B],\[sh-B,sh,H-B,H]], i, j, y, piece, pw, ph;
  for(i=0;i<3;i++){ for(j=0;j<3;j++){
   var sx0=xs\[i]\[0], sx1=xs\[i]\[1], dx0=xs\[i]\[2], dx1=xs\[i]\[3], sy0=ys\[j]\[0], sy1=ys\[j]\[1], dy0=ys\[j]\[2], dy1=ys\[j]\[3];
   pw=dx1-dx0; ph=dy1-dy0; if(pw<=0||ph<=0||sx1<=sx0||sy1<=sy0) continue;
   piece=pilStretch(cropA(P.d,sw,sx0,sy0,sx1-sx0,sy1-sy0),sx1-sx0,sy1-sy0,pw,ph);
   for(y=0;y<ph;y++) out.set(piece.subarray(y*pw*4,(y+1)*pw*4),((dy0+y)*W+dx0)*4);
  } }
  NINEC\[key]=unpremul(out);
 }
 var x=c.getContext('2d'), id=x.createImageData(W,H); id.data.set(NINEC\[key]); x.putImageData(id,0,0);
 return c;
}
function faceBox(c){
 var x=c.getContext('2d'), w=c.width, h=c.height, d=x.getImageData(0,0,w,h).data, cx=Math.floor(w/2), cy=Math.floor(h/2), f=\[d\[(cy*w+cx)*4],d\[(cy*w+cx)*4+1],d\[(cy*w+cx)*4+2]];
 function same(px,py){ var o=(py*w+px)*4; return Math.max(Math.abs(d\[o]-f\[0]),Math.abs(d\[o+1]-f\[1]),Math.abs(d\[o+2]-f\[2]))<=18; }
 var l=cx, r=cx, t=cy, b=cy;
 while(l-1>=0&&same(l-1,cy)) l--; while(r+1<w&&same(r+1,cy)) r++; while(t-1>=0&&same(cx,t-1)) t--; while(b+1<h&&same(cx,b+1)) b++;
 return \[l,t,r+1,b+1];
}
function Layer(host,ox,oy){ this.host=host; this.ox=ox; this.oy=oy; }
Layer.prototype.put=function(c,x,y){ c.style.left=(fxa(x)-this.ox)+'px'; c.style.top=(fya(y)-this.oy)+'px'; this.host.appendChild(c); return c; };
Layer.prototype.putF=function(c,xf,yf){ c.style.left=(xf-this.ox)+'px'; c.style.top=(yf-this.oy)+'px'; this.host.appendChild(c); return c; };
Layer.prototype.text=function(t,x,cy,px,role,color,align,w,track,stroke){
 t=String(t); role=role||'reg'; var size=fpx(px), tw=twb(t,role,px,track), x0=(x+G.dx)*G.ss;
 if(align==='center') x0+=w*G.ss/2-tw/2; else if(align==='right') x0+=w*G.ss-tw;
 var m=fm(role,size), base=(cy+G.dy)*G.ss+(m.ca-m.cd)/2, top=base-m.asc, sp, sk;
 function mk(){ var s=el('span','t'); s.textContent=t; s.style.font=size+'px '+FAM\[role]; s.style.lineHeight=(m.asc+m.desc)+'px'; s.style.left=(x0-this.ox)+'px'; s.style.top=(top-this.oy)+'px'; if(track) s.style.letterSpacing=(track*G.ss)+'px'; return s; }
 if(stroke){ sk=mk.call(this); sk.style.color=stroke; sk.style.webkitTextStroke=(2*Math.max(1,Math.round(2*G.ss)))+'px '+stroke; this.host.appendChild(sk); }
 sp=mk.call(this); sp.style.color=color||WHITE; this.host.appendChild(sp);
 if(sk){ sp.stroke=sk; }
 return sp;
};
function keyPiece(k){
 var g={Left:String.fromCharCode(8592),Right:String.fromCharCode(8594),Up:String.fromCharCode(8593),Down:String.fromCharCode(8595)};
 if(k==='Enter'||k==='Esc'||k==='Ctrl') return {n:'key_'+k.toLowerCase(),letter:null};
 return {n:'key_sq',letter:g\[k]||k};
}
var HF={band:'hintband',bandX:1271,bandY:1012,right:1896,cy:1033,kg:9,pg:32,sg:8,inset:2};
var LETTER_ROW={'1080':18.5,'1440':25.0};
function hintDraws(L,sdx,pairs,stroke){
 var sc=G.ss, kg=Math.round(HF.kg*sc), pg=Math.round(HF.pg*sc), sg=Math.round(HF.sg*sc), cur=Math.round((HF.right+sdx)*sc)-Math.round(HF.inset*sc), ops=new Array(), first=HF.right, p, i, j, parts, ink, right, placed, kp, gw, kx, lf, q;
 for(p=pairs.length-1;p>=0;p--){
  ink=inkf(pairs\[p]\[1],'hint',24); right=cur-(ink\[1]-ink\[0])-kg; placed=new Array(); parts=pairs\[p]\[0].split('+');
  for(j=parts.length-1;j>=0;j--){ kp=keyPiece(parts\[j]); gw=sz(lo(kp.n)\[0]); kx=pyround((right-gw)/sc-sdx); lf=(sc===1)?(kx+sdx):Math.round((kx+sdx)*sc); placed.push({kp:kp,kx:kx,lf:lf,gw:gw}); right=lf-sg; }
  q=placed\[0]; ops.push({k:'text',t:pairs\[p]\[1],x:(q.lf+q.gw+kg-ink\[0])/sc-sdx});
  for(i=0;i<placed.length;i++) ops.push({k:'key',kp:placed\[i].kp,x:placed\[i].kx,lf:placed\[i].lf,gw:placed\[i].gw});
  q=placed\[placed.length-1]; cur=q.lf-pg; first=q.kx;
 }
 return {ops:ops,first:first};
}
function drawHints(L,sdx,sdy,pairs,stroke){
 var r=hintDraws(L,sdx,pairs,stroke), i, o, ox=G.dx, oy=G.dy, kh, c, sp, out=new Array();
 G.dx=sdx; G.dy=sdy;
 for(i=0;i<r.ops.length;i++){
  o=r.ops\[i];
  if(o.k==='text'){ sp=L.text(o.t,o.x,HF.cy,24,'hint',WHITE,'left',0,0,stroke); out.push(sp); if(sp.stroke) out.push(sp.stroke); continue; }
  kh=lo(o.kp.n)\[1]; c=L.put(cvRaw(o.kp.n),o.x,HF.cy-Math.floor(kh/2)); out.push(c);
  if(o.kp.letter){ var tf=fya(HF.cy-Math.floor(kh/2)), mid=o.lf+o.gw/2, size=fpx(22), m=fm('hint',size), ink=inkf(o.kp.letter,'hint',22), s2=el('span','t'); s2.textContent=o.kp.letter; s2.style.font=size+'px '+FAM.hint; s2.style.color='#091538'; s2.style.lineHeight=(m.asc+m.desc)+'px'; s2.style.left=(mid-(ink\[0]+ink\[1])/2-L.ox)+'px'; s2.style.top=(tf+LETTER_ROW\[G.set]+(m.ca-m.cd)/2-m.asc-L.oy)+'px'; L.host.appendChild(s2); out.push(s2); }
 }
 G.dx=ox; G.dy=oy;
 return {els:out,first:r.first};
}
function animateEl(e,frames,ms,ease,delay){ try{ return e.animate(frames,{duration:ms,easing:ease||'linear',delay:delay||0,fill:'both'}); }catch(err){ return null; } }
var EASE={cubicOut:'cubic-bezier(0.215,0.61,0.355,1)',quadIn:'cubic-bezier(0.55,0.085,0.68,0.53)',quadOut:'cubic-bezier(0.25,0.46,0.45,0.94)',backOut:'cubic-bezier(0.175,0.885,0.32,1.275)',sine:'cubic-bezier(0.445,0.05,0.55,0.95)',lin:'linear'};

var CTL='mapwindow.cardoverlay';
var CARD={gap:16,edge:24,minW:380,maxW:560,pad:30,px:18,pitch:27,namePx:24,maxLines:12,wordPad:40,iconK:2,iconGap:16,nameH:34,rowGap:14,valueGap:24,maxRows:8,head:78,sr:10,sb:9};
var root=document.getElementById('root');
var PEND=null, CUR=null, SEQ=0, CLOSING=null, ICON=null;
function cardPlan(o){
 var lead=0, need=new Array(), rows=(o.rows||new Array()).slice(0,CARD.maxRows), i, lines, w, word, shown, h, nameBlock, ih=0;
 if(o.iw){ lead=o.iw*CARD.iconK+CARD.iconGap; ih=o.ih*CARD.iconK; }
 need.push(width(o.name,'bold',CARD.namePx)+lead+(o.value?(width(o.value,'bold',CARD.namePx)+CARD.valueGap):0));
 if(o.meta) need.push(width(o.meta,'reg',CARD.px)+lead);
 if(o.foot) need.push(width(o.foot,'reg',CARD.px));
 for(i=0;i<rows.length;i++) need.push(width(rows\[i]\[0],'reg',CARD.px)+width(rows\[i]\[1],'reg',CARD.px)+CARD.valueGap);
 lines=o.text?textLines(o.text,CARD.maxW-2*CARD.pad,CARD.px):new Array();
 for(i=0;i<lines.length;i++) need.push(width(lines\[i],'reg',CARD.px));
 word=o.kind?(width(o.kind,'bold',30,1)+2*CARD.wordPad):0;
 var mx=0; for(i=0;i<need.length;i++) if(need\[i]>mx) mx=need\[i];
 w=Math.trunc(Math.max(CARD.minW,word,Math.min(CARD.maxW,mx+2*CARD.pad+2)));
 if(w<CARD.maxW&&o.text) lines=textLines(o.text,w-2*CARD.pad,CARD.px);
 shown=lines.slice(0,CARD.maxLines);
 nameBlock=Math.max(ih,CARD.nameH+(o.meta?CARD.pitch:0));
 h=CARD.head+nameBlock+12+shown.length*CARD.pitch;
 if(rows.length) h+=CARD.rowGap+rows.length*CARD.pitch;
 if(o.foot) h+=CARD.pitch+6;
 h+=26;
 return {w:w+CARD.sr,h:h+CARD.sb,lines:lines,shown:shown,rows:rows,nameBlock:nameBlock,ih:ih};
}
function cardPlace(box,w,h){
 var vw=G.rw, vh=G.rh, right=box\[2]+CARD.gap, left=box\[0]-CARD.gap-w, x, flipped;
 if(right+w>vw-CARD.edge){ x=left; flipped=true; } else { x=right; flipped=false; }
 var y=Math.min(Math.max(CARD.edge,box\[1]-6),vh-CARD.edge-h);
 return \[x,y,flipped];
}
function drawCard(o,plan,x,y,first){
 var grp=el('div','a grp'), L=new Layer(grp,fxa(x),fya(y)), fw=visW(plan.w), tx=x+CARD.pad, ty=y+CARD.head, tw=fw-2*CARD.pad, i, yy, top, nx=tx, parts={};
 grp.style.left=fxa(x)+'px'; grp.style.top=fya(y)+'px';
 L.put(nineD('popup',plan.w,plan.h,26,59,26,26),x,y);
 if(o.kind) L.text(o.kind,x,y+30,30,'bold',WHITE,'center',fw,1);
 if(ICON&&plan.ih){ var ic=ICON.cloneNode(); ic.className='a px'; ic.style.width=sz(o.iw*CARD.iconK)+'px'; ic.style.height=sz(o.ih*CARD.iconK)+'px'; L.put(ic,tx,ty+fdiv(plan.nameBlock-plan.ih,2)); nx=tx+o.iw*CARD.iconK+CARD.iconGap; }
 top=ty+fdiv(plan.nameBlock-(CARD.nameH+(o.meta?CARD.pitch:0)),2);
 L.text(o.name,nx,top+fdiv(CARD.nameH,2),CARD.namePx,'bold',NAVY);
 if(o.value) L.text(o.value,tx,top+fdiv(CARD.nameH,2),CARD.namePx,'bold',NAVY,'right',tw);
 if(o.meta) L.text(o.meta,nx,top+CARD.nameH+fdiv(CARD.pitch,2)-4,CARD.px,'reg',SOFT);
 yy=ty+plan.nameBlock+12;
 var view=plan.lines.slice(first,first+CARD.maxLines);
 for(i=0;i<view.length;i++){ L.text(view\[i],tx,yy+fdiv(CARD.pitch,2),CARD.px,'reg',NAVY); yy+=CARD.pitch; }
 if(plan.lines.length>CARD.maxLines) scrollbar(L,tx+tw+8,ty+plan.nameBlock+16,view.length*CARD.pitch-8,first/plan.lines.length,CARD.maxLines/plan.lines.length);
 if(plan.rows.length){ yy+=CARD.rowGap; for(i=0;i<plan.rows.length;i++){ L.text(plan.rows\[i]\[0],tx,yy+fdiv(CARD.pitch,2),CARD.px,'reg',NAVY); L.text(plan.rows\[i]\[1],tx,yy+fdiv(CARD.pitch,2),CARD.px,'reg',NAVY,'right',tw); yy+=CARD.pitch; } }
 if(o.foot){ yy+=6; L.text(o.foot,tx,yy+fdiv(CARD.pitch,2),CARD.px,'reg',SOFT); }
 return grp;
}
function visW(w){ return w-CARD.sr; }
function scrollbar(L,x,y,h,start,size){
 var tr=tallC('scr_track',h,4); L.put(tr,x,y);
 var th=Math.max(lo('scr_thumb')\[1],pyround((h+4)*size)), ty=y-2+pyround((h+4-th)*start), bar=tallC('scr_thumb',th,6);
 L.putF(bar,fxa(x)-Math.floor((bar.width-tr.width+1)/2),fya(ty));
}
function setCard(pk){ var o=null; try{ o=JSON.parse(dec(pk)); }catch(e){ o=null; } if(!o) return; PEND=o; if(o.icon){ var im=new Image(); im.onload=function(){ ICON=im; PEND.iw=im.naturalWidth; PEND.ih=im.naturalHeight; if(ARTOK) show(); }; im.onerror=function(){ ICON=null; if(ARTOK) show(); }; im.src=String(o.icon); return; } ICON=null; if(ARTOK) show(); }
function show(){
 var o=PEND; PEND=null; if(!o) return;
 setGeo(o.g||{}); G.dx=0; G.dy=0;
 if(CLOSING){ clearTimeout(CLOSING); CLOSING=null; }
 SEQ=+o.seq;
 var plan=cardPlan(o), box=\[o.box\[0]/G.ss,o.box\[1]/G.ss,o.box\[2]/G.ss,o.box\[3]/G.ss], pl=cardPlace(box,plan.w,plan.h), old=CUR, stage=document.getElementById('stage');
 var grp=drawCard(o,plan,pl\[0],pl\[1],0); stage.appendChild(grp);
 CUR={g:grp,o:o,plan:plan,x:pl\[0],y:pl\[1],first:0,flip:pl\[2]};
 var x0=fxa(pl\[0])-MARGIN, y0=fya(pl\[1])-MARGIN, x1=fxa(pl\[0]+plan.w)+MARGIN, y1=fya(pl\[1]+plan.h)+MARGIN;
 if(old&&old.g.parentNode){ x0=Math.min(x0,parseFloat(old.g.style.left)-MARGIN); y0=Math.min(y0,parseFloat(old.g.style.top)-MARGIN); x1=Math.max(x1,parseFloat(old.g.style.left)+old.g.offsetWidth+MARGIN); y1=Math.max(y1,parseFloat(old.g.style.top)+old.g.offsetHeight+MARGIN); var og=old.g; animateEl(og,\[{opacity:1},{opacity:0}],70,EASE.quadIn,0); setTimeout(function(){ if(og.parentNode) og.parentNode.removeChild(og); },80); }
 place(x0,y0,x1,y1);
 var d=sz(8)*(pl\[2]?1:-1);
 animateEl(grp,\[{opacity:0,transform:'translateX('+d+'px)'},{opacity:1,transform:'translateX(0px)'}],old?100:120,EASE.cubicOut,old?35:0);
 wsc(CTL,{'is-visible':'true'});
 topic({cardpage:'shown',seq:SEQ});
}
var MARGIN=24;
function place(x0,y0,x1,y1){
 var t=G.t||1, p0=\[G.px0+x0*t,G.py0+y0*t], p1=\[G.px0+x1*t,G.py0+y1*t], px=Math.round(p0\[0]), py=Math.round(p0\[1]);
 root.style.transform=(t===1)?('translate('+(-x0)+'px,'+(-y0)+'px)'):('translate('+(G.px0+0-px)+'px,'+(G.py0-py)+'px) scale('+t+')');
 wsc(CTL,{pos:px+','+py,size:(Math.round(p1\[0])-px)+'x'+(Math.round(p1\[1])-py)});
}
function closeOut(){ if(!CUR) return; var g=CUR.g; CUR=null; animateEl(g,\[{opacity:1},{opacity:0}],80,EASE.lin,0); CLOSING=setTimeout(function(){ CLOSING=null; if(g.parentNode) g.parentNode.removeChild(g); if(!CUR) wsc(CTL,{'is-visible':'false'}); },90); }
document.addEventListener('wheel',function(e){ if(!CUR||CUR.plan.lines.length<=CARD.maxLines) return; var n=Math.max(0,Math.min(CUR.plan.lines.length-CARD.maxLines,CUR.first+((e.deltaY>0)?1:-1))); if(n===CUR.first) return; CUR.first=n; var g=drawCard(CUR.o,CUR.plan,CUR.x,CUR.y,n); CUR.g.parentNode.replaceChild(g,CUR.g); CUR.g=g; e.preventDefault(); },{passive:false});
document.addEventListener('mousedown',function(e){ if(e.button===0) topic({cardpage:'close',seq:SEQ}); });
document.addEventListener('keydown',function(e){ if(e.key==='Escape'){ topic({cardpage:'close',seq:SEQ}); e.preventDefault(); } });
document.addEventListener('contextmenu',function(e){ e.preventDefault(); });
ARTCB=function(){ if(PEND) show(); };
function boot(){ topic({cardpage:'ready'}); }
if(window.BYOND){ boot(); } else { window.addEventListener('byond-ready',boot); }

</script></body></html>
"}

/proc/GameUISheetPageHTML(id)
	return {"<!DOCTYPE html><html><head><meta charset='utf-8'><title>p201sheet</title><style>
html,body{margin:0;padding:0;background:transparent;overflow:hidden;width:100%;height:100%}
body{user-select:none;-webkit-user-select:none;font-kerning:none;font-variant-ligatures:none;cursor:default}
#root{position:absolute;left:0;top:0;transform-origin:0 0}
#veil{position:absolute;left:0;top:0;display:none;background:rgba(8,14,30,0.7216)}
#stage{position:absolute;left:0;top:0;outline:0}
.a{position:absolute;left:0;top:0}
.grp{will-change:transform,opacity}
.nine{box-sizing:border-box;border-style:solid;border-color:transparent}
.t{position:absolute;white-space:pre;pointer-events:none;margin:0;padding:0}
.in{position:absolute;margin:0;padding:0;border:0;outline:0;background:transparent;box-sizing:border-box;font-kerning:none}
textarea.in{resize:none;overflow-y:auto;overflow-x:hidden;white-space:pre-wrap;word-wrap:break-word}
textarea.in::-webkit-scrollbar{width:0}
.in::placeholder{color:#5a6aa6;opacity:1}
.hit{position:absolute;background:transparent}
.head{cursor:move}
canvas.a{display:block}
.sh{position:absolute}
.px{image-rendering:pixelated}
.clip{overflow:visible}
.rsz{cursor:nwse-resize}
.bar{cursor:move}
.lk{cursor:pointer}
</style></head><body><div id='root'><div id='veil'></div><div id='stage' tabindex='-1'></div></div><script>
var LO={area:\[192,192],arr_dn:\[47,41],arr_up:\[47,41],band:\[832,65],btn_focus:\[328,105],btn_idle:\[291,74],btn_off:\[291,74],btn_on:\[291,74],dbrule:\[1316,74],gmark:\[43,43],hexa:\[57,49],hintband:\[649,43],key_ctrl:\[53,36],key_enter:\[53,36],key_esc:\[53,36],key_sq:\[38,38],pill:\[503,53],pointer:\[60,60],popup:\[192,192],ring:\[18,18],row_brk:\[604,93],row_idle:\[569,60],row_on:\[569,60],scr_thumb:\[8,16],scr_track:\[5,13],secrule:\[423,7],sel1:\[32,32],sel2:\[32,32],sel3:\[32,32],sel4:\[32,32],win:\[192,192],winbar:\[315,49]};
var MET_CH=\[32,33,34,35,36,37,38,39,40,41,42,43,44,45,46,47,48,49,50,51,52,53,54,55,56,57,58,59,60,61,62,63,64,65,66,67,68,69,70,71,72,73,74,75,76,77,78,79,80,81,82,83,84,85,86,87,88,89,90,91,92,93,94,95,96,97,98,99,100,101,102,103,104,105,106,107,108,109,110,111,112,113,114,115,116,117,118,119,120,121,122,123,124,125,126,160,161,162,163,164,165,166,167,168,169,170,171,172,173,174,175,176,177,178,179,180,181,182,183,184,185,186,187,188,189,190,191,192,193,194,195,196,197,198,199,200,201,202,203,204,205,206,207,208,209,210,211,212,213,214,215,216,217,218,219,220,221,222,223,224,225,226,227,228,229,230,231,232,233,234,235,236,237,238,239,240,241,242,243,244,245,246,247,248,249,250,251,252,253,254,255,256,257,258,259,260,261,262,263,264,265,266,267,268,269,270,271,272,273,274,275,276,277,278,279,280,281,282,283,284,285,286,287,288,289,290,291,292,293,294,295,296,297,298,299,300,301,302,303,304,305,306,307,308,309,310,311,312,313,314,315,316,317,318,319,320,321,322,323,324,325,326,327,328,329,330,331,332,333,334,335,336,337,338,339,340,341,342,343,344,345,346,347,348,349,350,351,352,353,354,355,356,357,358,359,360,361,362,363,364,365,366,367,368,369,370,371,372,373,374,375,376,377,378,379,380,381,382,383,8208,8209,8210,8211,8212,8216,8217,8218,8220,8221,8222,8224,8225,8226,8230,8240,8249,8250,8364,8482,8592,8593,8594,8595,8596,8597,9650,9660,9664,9654,9733,9734,215,247,8734,8776,8800,8804,8805];
var ADV={bold16:'458bafb5778b5758aaaaaaaaaa66bcb9dbbbbaacc5abaecdadbabcbfbba888aa59a9a98aa55a5eaaaa788a9d999868c459bbb697d78c7d77c6659a46688efe9bbbbbbfbaaaa5555ccdddddadccccbaa999999f999995555aaaaaaab9aaaa9a9b9b9b9b9b9b9b9bdcba9a9a9a9a9cacacacacadb555555555588a5baaa5a5a8b8b8cacaca8cadadadahgb7b7b7a8a8a8a8b8bbc8cacacacacacafdb9ba9a9a9877b8g555889896fl55de888888gggg88ab8ccbb',bold18:'569cchd5779d6869cccccccccc67dedafdcddbced6bdbgdfcfcccddhdcc999bb5ababa8bb56b5gbbbb899baeaaa969d56acdc6a8f89d8f88e776bc57799gggaddddddgdbbbb6666edfffffbfddddccbaaaaaagaaaaa5555bbbbbbbcbbbbbabadadadadadadadadfecbababababaebebebebdbfc656565656599b6dbbb5b5b9c9d9dbdbdb9dbfbfbfbjic8c8c8c9c9c9c9c9ccd9dbdbdbdbdbdbhecaccacaca988c9i55699a9a6ho66ff999999iiii99bc9dedd',bold20:'67aedje688be696adddddddddd77efechedeeddff6cedifhdheddfejeedaaadc6bcbcb9cc66c6hcccc9aacbgbbba7ae67bdee7b9h9af9h99f886cd588aaiiiceeeeeeiedddd6666ffhhhhhcgffffedcbbbbbbibbbbb6666cccccccecccccbcbebebebebebebebegfddbdbdbdbdbfcfcfcfcfche6666666666aac6eccd6d6dadae9fcfcfcafchchchclke9e9e9dadadadadadefafcfcfcfcfcfcjgebedbdbdba99eak667aabab7jq66ghaaaaaakkkkaaceaffee',bold21:'67beejf699bf797beeeeeeeeee78fgfcifeffddgf6dfdigiehfeeffkfeeabadd6cdbdcadd67d6idddd9badbhcccb7bf67cefe7c9iabf9i99g886ce588abijjcffffffjfdddd6666ggiiiiidhffffeedccccccjbcccc6666dddddddfcddddcdcfcfcfcfbfbfbfbfhgedcdcdcdcdcgdgdgdgdfdie6666666666bbd7fddd6d6daeafagdgdgdbgdidididmlf9f9f9ebebebebeaeffafdfdfdfdfdfdkheceecececb99ebl667bbcbb8kr77hibbbbbbllllbbdfbggff',bold22:'67cfekg799cf797beeeeeeeeee88ghgdigfggeehg7dgejgieifefgflgfebbbed7cecedaed67d6jddeeabbdchcccb8bg67dfff8dajabg9ja9h887de698bbjkkdggggggkgeeee7777hgiiiiidiggggfedcccccckcdddd6666dddddddfdddddcecgcgcgcgcgcgcgcgihfedededededhehehehegdif7676767676bbd7gdde6e6ebfagagdgdgdbgdidididomfafafaebebebebfbffgbgdgdgdgdgdgdlhfcfecececb99fbm667bbccc8kt77ijbbbbbbmmmmbbdfbghgg',bold24:'78dgfmh7aadh8a8cffffffffff89hihekhghhffji7ehflikgkhggihnhhgcccff7dfdfebff78e7lfeffbccedjdddc8ch78eghh8ebkbciakbai997eg6a9cclmmehhhhhhmhffff7777iikkkkkfjiiiihgfddddddmdeeee7777efeeeeeheeeeedfdhdhdhdhdhdhdhdhjigfefefefefejfjfjfjfifkg7777777777cce8heef7f7fcgbhbifififcifkekekeqnhbhbhbgcgcgcgcgcghhcieieieieieienjhdhgdgdgdcaagco778ccddd9mv88jlccccccooooccfhciihh',bold26:'79eihoj8bbei8b8dhhhhhhhhhh9ajkjfmihjighkj8gignjmhlihhjiojihdddhg8egegfcgg78g7nggggcddgelfeed9dj79fhii9fcmcdjbmcbkaa8fh7aaddnonfiiiiiiojgggg8888kjmmmmmgljjjjihgeeeeeeoeffff7777gggggggifggggegeieieiejejejejeilkhgfgfgfgfgfkgkgkgkgjgmi8787878787ddg8iggg7g7gdhcjcjgjgjgdjgmgmgmgspicicichdhdhdhdhdhijdjgjgjgjgjgjgolieihehehedbbidq889ddeee9oy88lmddddddqqqqddgidjkjj',bold27:'79eihpj8bbej9c9ehhhhhhhhhhaajljgnjijjhhlk8gjhokmimjiikjpjjidedhg8fhfhfdhh89g8nhghhcedgflfffe9ej79gijj9fcncekcncblaa8gh7badeooogjjjjjjpjhhhh8888lkmmmmmhmkkkkjihffffffofffff8888ghgggggjgggggfhfjfjfjfjfjfjfjfjmlihfhfhfhfhflhlhlhlhkhni8888888888eeg9jggh8h8hdidjdkhkhkhekhmgmgmgtqjcjcjcieieieieidijkdkgkgkgkgkgkgpljfjifififeccier889eefefapz88mneeeeeerrrreehjekljj',bold28:'89fjiqk9bbfj9c9eiiiiiiiiiiaaklkgnkjkkiimk9hkiplninjijlkqkjidedih9ghfhgdhh89h8ohhhhcedhfmgffeaek89gjkjagdodekcocclbb9hi7bbeepppgkkkkkkpkiiii9999llnnnnnhnlllljihggggggpfgggg8888hhhhhhhjghhhhfhfkgkgkgkfkfkfkfknljigigigigigmhmhmhmhkhnj9898989898eeh9khhi8i8iejdkdlhlhlhelhnhnhnhurjcjcjcieieieiejdjjkdlhlhlhlhlhlhqmjfjifififeccjes889eegffaqB99noeeeeeesssseehjellkk',bold29:'89fkjrl9ccfk9d9fjjjjjjjjjjablmlholjllijml9hliqmojokjjlkrlkjefeii9gigiheii89h8pihiidfehgngggfafl89hjkkahdodfldodcmbb9hj7cbefpqqhllllllqliiii9999mmoooooinllllkjiggggggqghhhh8888hihhhhhkhhhhhgiglglglglglglglglomjihihihihihmimimimiliok9898989898ffh9lhhi8i8iejelemimimifmiohohohvskdkdkdjfjfjfjfjejklelhlhlhlhlhlhrnkgkjgjgjgfddkft88affgfgarC99npffffffttttffikfmmll',bold30:'8agkjsl9ccgladafjjjjjjjjjjbbmnmhplklljjnm9iljqmpjpljkmlsllkefeji9hjgjheji99i9qiijjdfeigohhhfbfm8ahkllbhepefmdpddnbb9ij8cbffqrrhllllllrljjjj9999nmpppppiommmmljihhhhhhrghhhh9999iiiiiiilhiiiihjhlhlhlhlglglglglonkjhjhjhjhjhnjnjnjnjmipk9999999999ffi9liij9j9jekelemimimifmipipipiwtldldldjfjfjfjfkeklmemimimimimimisolhlkhkhkhfddkfu99affhggbsD99oqffffffuuuuffilfmnll',bold32:'9ahmlunaddhmaeagllllllllllbcnonjrnlnnklpnajnksorlqmllnmunmlfgfkjaikhkifkk9aj9skjkkegfjhpiiigbgn9ailmmbierfgnereeoccajl8dcggsttjnnnnnntnkkkkaaaaoorrrrrkqnnnnmlkiiiiiithiiii9999jkjjjjjmjjjjjikininininhnhnhnhnqolkikikikikipkpkpkpknkrma9a9a9a9a9ggjanjjk9k9kflfnfokokokgokrjrjrjyvmememelglglglglflmnfnjnjnjnjnjnjupmimlililigeemgw99bggihibuGaaqrggggggwwwwggkmgoonn',bold34:'9binmwoaeeiobfbhmmmmmmmmmmcdoqoktonoommqpalomupsmsomnpowonmghgmlajliljgllabkaulkllfhgkjrjjjicip9bknoncjftfipftfeqddbkm9edhiuvukoooooovommmmaaaaqpssssslrppppnmljjjjjjvijjjjaaaaklkkkkkokkkkkjljojojojoioioioiosqnmjmjmjmjmjqlqlqlqlplsnaaaaaaaaaahhlbokkmamalgngogplplplhplskskskAxofofofmhmhmhmhngnopgpkpkpkpkpkpkwrnjnmjmjmjhffnhyaabhhjijcwIbbrthhhhhhyyyyhhlohpqoo',bold35:'abionwpbeeiobfbinnnnnnnnnncdprpktpnppmmrqblpmvqtntonnqoxponhihmlbkmjmkgmlablaullmmgihljskjjicipabknpockgugiqfugfrddbln9edhivwvkppppppwpmmmmbbbbrqtttttlsqqqqonlkkkkkkwjkkkkaaaallllllloklllljmjpkpkpkpjpjpjpjpsrnmkmkmkmkmkrmrmrmrmqltobababababaiilbpllmamamhnhphqlqlqliqltltltlByogogognininininhnophqlqlqlqlqlqlxsojonjnjnjiffoizaaciijijdxKbbsuiiiiiizzzziiloiqrpp',bold36:'acjpnxqbffjpcgcinnnnnnnnnnddqrqluqoqpnnsqbmqnwrunupnoqpyqpohihnmbkmkmkhmmablavmmmmgihmkskkkjdjqacloppdlgugjqgugfreebln9eeijwxwlqqqqqqxqnnnnbbbbsruuuuumtqqqqpnmkkkkkkxkkkkkaaaammmmmmmplmmmmkmkqkqkqkqkqkqkqkptsonknknknknksmsmsmsmqmuobababababaiimbqllnananhohqhrmrmrmirmumumumCzpgpgpgninininiohopqhqmqmqmqmqmqmyspkpokokokiggpiAbbciikjkdxLbbtviiiiiiAAAAiimpirrqq',bold37:'acjpoyqbffjqcgcjoooooooooodersrmvqpqqnotrbmqnxsvovqoprqzqqoijiomblnknlhnnbcmbwnmnngjimktlkkjdjraclpqqdlhvhjrgvggseebmo9feijwyxmqqqqqqyqnnnnbbbbssvvvvvnurrrrqonllllllykllllbbbbmnmmmmmqmmmmmknkqlqlqlqkqkqkqkquspnlnlnlnlnltntntntnrnvpbbbbbbbbbbjjmcqmmnbnbnipiqisnsnsnjsnvmvmvmEAqgqgqgojojojojpipqrirmrmrmrmrmrmztqkqokokokjggpjBbbcjjljkdyMccuwjjjjjjBBBBjjnqjssqq',bold38:'bckqozrcggkqcgcjoooooooooodertrmwrprrootscnroxswpvqppsrArqpijionclolomionbcnbxnnoohjinlulllkdkrbcmprqdmhwhksgwhgtffcnpaffjkxyymrrrrrrzroooocccctswwwwwnvssssqpnllllllylmmmmbbbbnnnnnnnqmnnnnlnlrlrlrlrlrlrlrlrvtpomomomomomtotototosnwqcbcbcbcbcbjjncrnnoboboipirisnsnsnjsnwnwnwnFBqhqhqhpjpjpjpjpipqsisnsnsnsnsnsnAuqlqplplpljggqjCbbdkklklezOccvwjjjjjjCCCCjjnqjstrr',bold40:'bdlrqBtcgglsdhdkqqqqqqqqqqeftutnysrtspqvtcospzuxqxsqrtsCssqjkjpocmpmpnjpobdobzooppikjomwmmmleltbdnrsseniyilthyihuffcoqagfklzAAnssssssAtppppccccvuxxxxxowttttsqpmmmmmmAmnnnnbbbbooooooosnoooompmsmsmsmtmtmtmtmswvrpnpnpnpnpnvpvpvpvptoyrcbcbcbcbcbkkodsoopbpbpjrjtjuououokuoxoxoxoHDsisisiqkqkqkqkrjrstjtotototototoCwsmsqmqmqmkhhrkEccdllmlmeBQddwykkkkkkEEEEkkoskuutt',bold43:'cemtsEvdiinuejemssssssssssfgvxvpAvtvursxvdqvrCwAsAustwuEvuslmlrqdornrokrqceqcBqqrrjmlqnyooomfmvceptuufpjAkmvjAjixggdqsbhglmCDDpvvvvvvDvrrrrddddxwAAAAAqzwwwwusqooooooDnooooccccqqqqqqqupqqqqorovovovovnvnvnvnuzxtrororororoxrxrxrxrvqAtdcdcdcdcdcmmqevqqrcrcrltkvkwqwqwqmwqAqAqAqKGujujujsmsmsmsmtltuvlwqwqwqwqwqwqEyuousososomjjtmHddemmonofEUeezBmmmmmmHHHHmmqumwxvv',bold45:'cfovtGweiiovejenttttttttttghwywqCwuwwttzxerwsEyBtBvtuxvGwvtmnmtrepsosqlssderdDsrssknmroApppngnwcfquwvgqkCknxjCkjyhhertcihmnDFEqwwwwwwFwtttteeeeyyBBBBBsAxxxxvtsppppppFoqqqqddddrsrrrrrvqrrrrpspwpwpwpwowowowowByutqtqtqtqtqzszszszsxsCvededededednnrewrrsdsdsmulwlysysysnysBrBrBrMIvkvkvktntntntnumuvxmxrxrxrxrxrxrGAvpvtptptpnjjvnJddfnnpopgGXeeACnnnnnnJJJJnnsvnyyww',bold48:'dgpxvJyfkkpxflfovvvvvvvvvvhiyAysEywyyuvBzftyuGAEvExvwzyJyxvnonvtfruqurnutefteGttuulontqCrqqphpzdgswyxhrmEmpzlElkAiifsvcjinpGIHsyyyyyyIyuuuuffffBAEEEEEtDzzzzxvtrrrrrrIqrrrreeeetttttttxsttttquqyryryryqyqyqyqyDBwurururururBuBuBuBuztExfefefefefeootfyttueueunwnynAtAtAtoAtEtEtEtPLxlxlxlvovovovownwxznztztztztztztJCxqxvqvqvqollxoMeegpprpqhJ~ffDFooooooMMMMootxoAAyy',bold51:'ehrzxLAgllrzgmgqxxxxxxxxxxijBDBuHAyAAwxDBgvAwJCGxGzxyBAMAzxpqpwvgswswtowvfgufIvvwwnqpvsEsssqiqBehtyAzitnHnqBmHnmDkkguxdkkpqJKKuAAAAAAKAwwwwggggDCGGGGGvFBBBBzxvssssssKsttttffffvvvvvvvzuvvvvswsAsAsAsAsAsAsAsAFDywtwtwtwtwtDwDwDwDwBvHzgfgfgfgfgfqqvgAuuwfwfwpyoAoCvCvCvqCvGvGvGvTOznznznxqxqxqxqypyzBpBvBvBvBvBvBvMEzszxsxsxsqmmzqPffhqqsrsiL~ggFIqqqqqqPPPPqqvzqCDAA',hint16:'456b9db4668c4758aaaaaaaaaa66bcbadaaab99bb5899dbbaca9abaeaaa888a94998988995685d999978898c889868b458aaa687dacb7d76c6649a576acdddaaaaaaada99995545cbbbbbb9cbbbbaaa999999e8888855459999999c99999898a9a9a9a8a8a8a8bbca9898989898b9b9b9b9b9da5555555555da8598895959797a7b9b9b9bb9b9b9b9dfa7a7a798989898a8a8a8b9b9b9b9b9b9eca8aa9a9a974798f444777997gh66begcgcgcgggggg9cecccc',hint18:'567cafc4779d5859bbbbbbbbbb77cecbfcbbcbacc6abafcdbdbabccgbbb898ba4aa9a99aa6696eaaaa899a9e99a969c569bcb698fbdc8f87e774ab577bdfffbccccccebbbbb5556dcdddddadccccbbbaaaaaag999995556aaaaaaadaaaaa9a9cacacab9b9b9b9cddcb9b9b9b9b9cacacacacaec6666656666fb96b99a5a5b8b8c8cacacaccadadadafhb8b8b8a9a9a9a9b9b9c9cacacacacacageb9bbababa848a9h555888aa8ij66cgidididiiiiiiadfdeee',hint20:'568ebge577af696acccccccccc77dfdcgdccdcbee6bccgeececbdddhccc9a9cb5bcacaabb67a6gbbbb9aabafaaba7ad56acdc7a9gded9g98f885bd688degggcddddddgccccc6656feeeeeeceddddcccbbbbbbhaaaaa6656bbbbbbbfbbbbbabadbdbdbcacacacadefdcacacacacaebebebebebgd6666666666gcb6caac6c6c9c9d9ebebebdebebebebhic9c9c9babababadadadadbdbdbdbdbdbhfcaccbcbcb959b9j556999bb9kl77ehkfkfkfkkkkkkcfhffff',hint21:'678eche588bf6a6adddddddddd88egedhdddeccee7bcchefdfdcdedidddaaadc5bcacbbcc77b7gcccc9abcbgbbbb7be67bded7b9hdfeaha8g885cd698dfhhhdddddddhdcccc6667fefffffcfeeeeddcbbbbbbiabbbb6656cccccccfcccccbcbdbdbebdadadadaeffecbcbcbcbcbecececececgd7676667677hdb7cbbc6c6c9c9d9ecececeecfcfcfcijd9d9d9cacacacadbdbebececececebecigdbddbdbdb95acak666999ccalm77eilflflfllllllcfigggg',hint22:'679fcif588bg6a6beeeeeeeeee88fhfeieddeddff7cddifgdgdceeejddeabadc5cdbdcbcd78c7hccddabbcchbbcb8bf67beee8baiegeaia9h885ce698egiiideeeeeeiddddd6667gfgggggdgeeeedddccccccjbcccc6667cccccccgcccccbdbecececdbdbdbdbeggedcdcdcdcdcfcfcfcfcfdhe7777777777idc7dcbd6d6dadaeafcfcfcffcgcgcgcikdadad9cbcbcbcbebebebececececececjhdbdececec95acal666aaacdamn88fjmgmgmgmmmmmmdgjghhh',hint24:'68agekh699ci7b7cffffffffff99gigfkfefgeegg8deekghehfdfgflfffbcbed6decedcee79d7jedeebccddicddc8cg68cfgf8cbkfhgbkbai995ef7a9fhkkkeffffffjfeeee7768hghhhhhehggggffeddddddlcdddd7767dedddddiedddddedfdfdgdfcfcfcfcghhgedededededgegegegegejf8787778787kfd8edce7e7ebebfbgegegeggehdhdhdkmfbfbfadcdcdcdcfcfcfcgdgdgdgdgdgdlifdffdfdfda6bdbn667aabdebop88gloioioiooooooeikiiii',hint26:'78aifli699dj7c7cgggggggggg99hkhglhgghffii8efflijgjgeghhmgggcccgf6efdfedff89e8kfeffcddfekdeed9di78dghg9eclgjhclcakaa6fg7bagjlllghhhhhhlgffff8878jijjjjjfjhhhhggfeeeeeemdeeee8878ffeeeeejfffffefehehehegdgdgdgdhjjhfefefefefeifififififkh8888888888lge8fedf7f7fcfbhbifififhifjejejemogcgcgbededededgdgdhdhfhfhfhfhehfmkgeggegegeb6cecp777bbcefcqr99inqjqjqjqqqqqqfjmjkkk',hint27:'79bifmj6aaek8d8dhhhhhhhhhhaaikihmhghigfji9eggmjjgkgfhihngghdddgf6egdgeeff8ae8lffggcdefeleeee9ei79ehih9ecmhjidmdbkaa6fh8bahjmmmghhhhhhmhgggg8879kjjjjjjgkiiiigggeeeeeendeeee8878fffffffkfffffefeheheiehdhdhdhdijkigegegegegejfjfjfjfiflh8898889898mge9geeg8g8gcgchcjfjfjfijfjfjfjfnpgcgcgcfdfdfdfdheheheififififieifnlgegheheheb7cfdq778cccfgcrs99inrkrkrkrrrrrrgknkkkk',hint28:'89bjgnj7aael8d8dhhhhhhhhhhaajljhnihhiggjj9fggnjkhkhfiiiohhhdddhg7fgegfegg9af9mggggdeegfmeffeaej89ehihafcnikidndblbb6gi8bbiknnnhiiiiiimhgggg8879kjkkkkkgkiiiihhhffffffoeffff8879ggggggglgggggfgfifififheheheheikkigfgfgfgfgfjgjgjgjgjgmi9999989999nhf9gffg8g8gcgcicjgjgjgijgkgkgkgnqhdhdhcfefefefeieieieigigigigifigomhfhhfhfhfc7dgdq778ccdggdstaajoskskskssssssglollll',hint29:'89bkgok7bbfl8e8eiiiiiiiiiibajmjiojhijhhkk9fhhoklhligijjpiiieeehg7fhehffgh9af9ngghhdefgfmffgfafk89fijiafdoiljeoebmbb7gi8cbilooohjjjjjjnihhhh8889lklllllhljjjjiihffffffpeffff9989ggggggglgggggfhfjfjfjfieieieiejlljhfhfhfhfhfkgkgkgkgkhnj9999999999oif9hffh8h8hdhdjdkgkgkgjkglglglgorididicgegegegeififjfjgjgjgjgjfjgpmifiigigigc7dger888dddghdtuaakptltltltttttthlpmmmm',hint30:'8ackhpl7bbfm8e9ejjjjjjjjjjbbknkjpjiikihlk9gihollimihjkjqiiieeeih7ghfhgfhh9bg9ohhhheffhgnfggfafk8afijjagdojmkeoecnbb7hj9cbjmpppijjjjjjoiiiii998amllllllhmkkkkiiiggggggqfgggg9989hhhhhhhmhhhhhghgjgjgkgififififklmkigigigigiglhlhlhlhkhoj999999a999pigaiggh8h9ididjdlhlhlhklhlhlhlhpsieieidhfhfhfhfjfjgjfkhkhkhkhkgkhqnigiigigigd7ehes888dddhheuvbblqumumumuuuuuuhmpmnnn',hint32:'9admiqm7ccgn9f9fkkkkkkkkkkcclolkqkjkljimmahjjqmnjnjiklkskkkfffji8hjgjhgiiabhapiiiieggihpghhgbgm9agklkbheqknlfqfdocc7ik9dcknqqqjkkkkkkpkjjjj999anmnnnnninllllkkjhhhhhhsghhhh998aiiiiiiiniiiiihihkhkhlhkgkgkgkglnnljhjhjhjhjhmimimimimiplaaaaaaaaaaqjhajhhj9j9jejelemimimilminininirtjejejeigigigigkgkhlglililililhlispkhkkhkhkhe8fifu889eeeiifwxbbmswnwnwnwwwwwwinroooo',hint34:'9bdnjsn8cchp9gagllllllllllccnqnlsmklmkjnnbikksnokpljmmmtlllgggkj8ikhkihjjbcibrjjkkfhhjiqhiihchn9bhlmlcifslomgsgdqdd8jlaedlossslmmmmmmrlkkkkaa9bpnoooookpmmmmllkiiiiiithiiiiaa9ajjjjjjjpjjjjjijimimimilhlhlhlhmopmkikikikikinjnjnjnjnjrmbababababbslibkiikakakfkfmfnjnjnjmnjojojojsvlflflfjhjhjhjhmhmimhmjmjmjmjmimjtqlillililie8gjgw999fffjkgyzccntypypypyyyyyykptpqqq',hint35:'9beokto8ddiqagahmmmmmmmmmmddnqnmtmllnlkoobjlktoplpljmnmullmghglk8jkhkiikkbcibrkjkkghikiriijicio9bilnmcigtmpngtgeqdd8kmaedmptttlmmmmmmslllllaa9bpopppppkpnnnnllljjjjjjuhiiiiaa9bkkjjjjjqkkkkkikimjmjnjlhlhlhlhnppnlililililiokokokokokrmbbbbbbbbbbtlibliikakalglfmfokokoknokpjpjpjtwlglglfjhjhjhjhmimininknknknknjnkurlilmjmjmjf9gjhx99affgjkgzAccouzqzqzqzzzzzzkquqqqq',hint36:'aceokup8ddiqahahmmmmmmmmmmddoromunmmollpobjlltpqmqmknonvmmmhhhmk9jliljiklbdjbskkllgiikjsijjjcjoacimnmcjgtnqohtheree8knafenquuumnnnnnntmllllaaabqpqqqqqlqoooommljjjjjjvijjjjbb9bkkkkkkkqkkkkkjljnjnjnjmimimimioqqnljljljljljpkpkpkpkolsnbbbbbbbbbbtmjcljjlalalglgngpkpkpkopkqkqkqkuxmgmgmfkikikikininjniokokokokojokvsmjmmjmjmjf9gkhy99agggklgABddpvAqAqAqAAAAAAlqurrrr',hint37:'acfpluq9ddjrahbinnnnnnnnnnddpspnuomnomlppckmmupqmrmknoownnnhihml9kliljjllbdjbtllllhijljsjjkjdjpacjnondjgunrohuhfsee8lnbfenruuumooooootnmmmmbbacrpqqqqqlroooonnmkkkkkkwijjjjbbablllllllrllllljljokokokninininioqromjmjmjmjmjplplplplpltocbcbbbcbcbunkcmjjmamamgmgogplplploplqlqlqlvymhmhmgkikikikinjnjojololololokolwsnjnnknknkg9hlhzaaagghllhBCddpwBrBrBrBBBBBBlrvssss',hint38:'acfqlvq9eejsbibiooooooooooeeptpovonnpmmqqckmmvqrnrnlopoxnnniiinl9kmjmkjlmcdkcullmmhjjlktjkkkdkqacjnpodkhvorpiviftee9lobgeorvvvnoooooounmmmmbbacsqrrrrrmsppppnnnkkkkkkxjkkkkbbaclllllllsmllllkmkokokpknjnjnjnjprspmkmkmkmkmkqlqlqlqlqmuocccccbccccvnkcmkkmbmbmhmhohqlqlqlpqlrlrlrlwznhnhngljljljljojokojplplplplpkplxtnknnknknkg9hliAaabhhhlmhCEddqxCsCsCsCCCCCCmswsttt',hint40:'bdgrnxs9ffktbjbjppppppppppferurpxqopqnnrrdlnnxrtotompqqzoopjjjomalnknlknncelcvnmnnikkmlvklllelrbdkpqpelixptqjxjguff9npbgfptxxxoqqqqqqwpnnnnccbdtrtttttntqqqqooollllllzkllllccacmnmmmmmtnmmmmlnlqlqlqlpkpkpkpkqttqnlnlnlnlnlrnrnrnrnrnvqdcdcccdcdcxoldnllnbnbniniqhrnrnrnqrntmtmtmxBoioiohmkmkmkmkpkplqkqmqmqmqmqlqmzvoloplplplhaimjCbbbhhimniEGeerzEtEtEtEEEEEEntyuuuu',hint43:'cehtozuaggmwckclrrrrrrrrrrggtwtrzrqqspputenppzuvqvqorsrBqqqklkqoanplpnmopdfmdyooppjlmomxmmnmfmtcemqsrfmjzrvskzkhwggaorcigrvzzzqrrrrrryqppppccbevuvvvvvpvssssqqqnnnnnnBlnnnnddbdooooooowooooompmrnrnsnqlqlqlqlsvvspnpnpnpnpnuouououotpysededddededzqnepmmpcpcpjpjsjuououosuovovovoADqjqjqiololololrmrmsmsososososnsoBxqmqqnqnqnibkokFbbcjjjopkHJfftBHvHvHvHHHHHHpwAwwww',hint45:'ceivpBvbggnxdldmssssssssssgguyusBtrsuqqvueoqqBvwrwrptutDrrslmlrpboqmqonpqegoezppqqkmnpoznoonfnucenstsfnkBswulBliyhhapsdihswBBBrttttttAsqqqqddcexvwwwwwqxuuuurrrooooooDmooooddcepppppppxpppppoqotototosmsmsmsmuwxtqoqoqoqoqovpvpvpvpuqzteeeeeeeeeeBrofqonqdqdqkqktkvpvpvpuvpwpwpwpCFrkrkrjpmpmpmpmtntntnupupupupuoupDzrorsososojblplHccdkkkpqlJLggvDJxJxJxJJJJJJqxCxyyy',hint48:'dfjxrDxbhhpzdmenuuuuuuuuuuhhwAwuEvttwsrxwfpssDxytztruvvFttunnntrbqsosporrfhpfCrrssmoorpBopqphpwdfotvuhplDuzvmDmjAiibruekiuzDDDtvvvvvvCtsssseedfzxyyyyyszvvvvtttqqqqqqFoppppeecfrrrrrrrzrrrrrpspvqvqvqtotototowyzvspspspspspxrxrxrxrwrCvfffffeffffDtpgsppseseslslvlxrxrxrwxryryryrEItmtmtlrorororououpvpvrvrvrvrvqvrFBtptuququqkcmrnJdddllmrsmMOhhxGMzMzMzMMMMMMszFAAAA',hint51:'egkztGzcjjqBeoeowwwwwwwwwwjiyCywGxvvyutzygruuGzAvBvswxxIvvvooovtcrtptrqttgirgEtsttnpqtrDqrrqiqyegqvxwirnGwBxoGokCjjbtweljwBGGGvxxxxxxFvuuuuffegBzAAAAAtBxxxxvvurrrrrrIprrrrffdgttsssssBtttttrtrxrxrxrvpvpvpvpyABxurururururztztztztytExgggggfggggGvrgurqueueunumxmztztztyztAsAsAsHLvnvnvmspspspspwqwqxqxtxtxtxtxrxtIDvrvvrvrvrmdnsoMddemmnstnPRiizIPBPBPBPPPPPPtBHCCCC',reg16:'458bafb5778b5758aaaaaaaaaa66ccc9dbbbbaacc5abaecdadbabcbfbbb888aa59a9a97aa4594eaaaa788a9d999868b459bbb697e78c7e77c6659a46688eee9bbbbbbfbaaaa5555ccdddddadccccbaa999999f999994444aaaaaaab9aaaa9a9b9b9b9b9b9b9b9bdcba9a9a9a9a9cacacacacadb545454545488a5b99a4a4a7b7b7cacaca8cadadadahgb7b7b7a8a8a8a8b8bbc8cacacacacacafdb9bb9b9b9877b8g555889896fl55de888888gggg88ab8ccbb',reg18:'569cchd5779d6869cccccccccc67dedafdcddbced5bdbgefcfcccddhdcc999bb5ababa8bb56b5gbbbb899baeaaa969d56acdc6a8f89d8f88e775bb47799gggaddddddgdbbbb5555eefffffbeddddccbaaaaaagaaaaa5555bbbbbbbdabbbbabadadadadadadadadeecbababababaebebebebdbfc555555555599b6dbbb5b5b8c8d8ebebeb9ebfbfbfbjic8c8c8c9c9c9c9c9ccd9dbdbdbdbdbdbhecaccacaca988c9i55699a9a6gn55ff999999iiii99bd9eedd',reg20:'66aedie688ae696adddddddddd77efechedeeddgf6cedifhdheddfejeedaaadc6bcbcb9cc66c6hcccc9aacbgbbba7ae66bdee7b9h9af9h98f886cd588aahiiceeeeeeiedddd6666ffhhhhhcgffffedcbbbbbbibbbbb6666cccccccecccccbcbebebebebebebebegfddbdbdbdbdbgcgcgcgcfche6666666666aac6eccd6d6d9d9e9fcfcfcafchchchclke9e9e9dadadadadadef9fcfcfcfcfcfcjgebedbdbdba99eak667aabab7iq66ghaaaaaakkkkaaceaffee',reg21:'67bedjf699bf797adddddddddd78fgfcifeffddgf6dfdigieheeeffkfeeaaadd6cdbdcadd67c6idddd9aadbgcbbb7bf67cefe7c9i9af9i99g886cd588aaijjcffffffjfdddd6666ggiiiiidhffffeedccccccjbcccc6666dddddddfcddddbdbfcfcfcfbfbfbfbfhgedcdcdcdcdcgdgdgdgdfdie6666666666bbd7fccd6d6daeafagdgdgdbgdidididmle9e9e9eaeaeaeaeaeefafdfdfdfdfdfdkgebeebebebb99ebl667aacbb7jr66hibbbbbbllllbbdfbggff',reg22:'67bfekg799cf797beeeeeeeeee88ghgdjgfggeehg7dgejhieifefgflgfebbbed7cececaed67d6jddeeabbdchcccb8bg67dfff8cajabg9ja9h887de598bbjkkdggggggkgeeee7777hhiiiiidiggggfedcccccckccccc6666dddddddfdddddcdcgcgcgcgcgcgcgcgihfececececechehehehegdif7676767676bbd7gdde6e6eafagahdhdhdbhdidididnmfafafaebebebebfbffgagdgdgdgdgdgdlhfcfecececb99fbm667bbcbc8ks77ijbbbbbbmmmmbbdfbhhgg',reg24:'78cgfmh7aadh8a8cffffffffff89hihekhghhffji7fhflikfkhggihmhggbcbfe7dfdfebff77e7lfeffacbedjdddc8ch78eghg8ebkbciakbai997ef699cclmlehhhhhhmhffff7777iikkkkkfjiiiigffddddddmdeeee7777efeeeeeheeeeedfdhdhdhdhdhdhdhdhjigfefefefefejfjfjfjfifkg7777777777ccf7heef7f7fbgbhbifififcifkekekeqohahahagcgcgcgcgbggibieieieieieiemjgdggdgdgdcaagco778ccdcd8mv77jlccccccooooccfhciihh',reg26:'78dihoi8bbei8b8dhhhhhhhhhh9ajkjfmihjighkj8gignkmhmihhjiojihcdcgg8egegfcgg78f7nggggbdcgekeeed9dj78fhii9fbmcdjbmbbkaa8fh6aaddnnnfiiiiiiojgggg8888kkmmmmmgljjjjihgeeeeeeoeffff7777gggggggifggggegeieieiejejejejeilkhgfgfgfgfgfkgkgkgkgjgmi8787878787ddg8iffg7g7gchcjckgkgkgdkgmgmgmgsqibibibhdhdhdhdhchijcjgjgjgjgjgjgokieihehehedbbidq779ddeee9oy88lmddddddqqqqddgidkkjj',reg27:'89eihpj8bbej9c9dhhhhhhhhhh9aklkgnjijjhhlk8gjhoknhmjhikjpjjidddhg8fhfhfdhg88g8ngghhcddgflfffe9ej89fijj9fcncdkcncblaa8gh7baddnoogjjjjjjpjhhhh8888lknnnnngmkkkkjhgffffffpfffff8888gggggggjgggggfhfjfjfjfjfjfjfjfjllihfhfhfhfhflhlhlhlhkgni8888888888eeg8jggh8h8hdicjckgkgkgekgngngngtrjcjcjchdhdhdhdidiikdkgkgkgkgkgkgpljfjifififeccier889ddfef9pz88mneeeeeerrrreegjekljj',reg28:'89ejiqk8bbfk9c9eiiiiiiiiiiaakmkgokjkkiimk8hkiplninjijljqkjidedih8fhfhgdhh89h8ohhhhcedhfmgffeaek89gjkjagcodelcoccmbb8gi7bbeeoppgkkkkkkqkiiii8888llnnnnnhnlllljihffffffpfgggg8888hhhhhhhkghhhhfhfkfkfkfkfkfkfkfkmljigigigigigmhmhmhmhkhnj8888888888eeh9khhi8i8idjdkdlhlhlhelhnhnhnhusjcjcjcieieieiejdjjkdlhlhlhlhlhlhqmjfjifififeccjes889eefffaqA99noeeeeeesssseehkelmkk',reg29:'89fkjrl9ccfk9c9ejjjjjjjjjjablmlhokjllijml9ikiqmojokjjlkrlkjeeeih9gigigeii89h8pihiideehgngggfafl89hjkkagdpdelcpdcmbb9hi7bbeepqqhkkkkkkqliiii9999mmoooooinllllkjiggggggqggggg8888hihhhhhkhhhhhgigkgkgkglglglglglnmjigigigigigmimimimiliok9898989898ffi9khhi8i8iejdldmimimifmiohohohvskdkdkdjejejejejejklelhlhlhlhlhlhrnkgkjgjgjgfcckft88aeegfgarC99npffffffttttffikfmmll',reg30:'8afkjsl9ccgladafjjjjjjjjjjbbmnmhplklljjnm9iljqnpjpljkmlsllkefeji9higiheii89i8qiiiidfeigohggfafm8ahkllahdpefmdpddnbb9ij7cbffqrrhllllllrljjjj9999nnpppppiommmmljihhhhhhrghhhh8888iiiiiiilhiiiigiglhlhlhlglglglglonkjhjhjhjhjhninininimipk9898989898ffi9liij8j8jekelenininifnipipipiwtldldldjfjfjfjfkekkmemimimimimimisolglkgkgkgfddkfu99affgggarD99oqffffffuuuuffilfnnmm',reg32:'9agmltnaddhmaeagkkkkkkkkkkbcnpnirnlnnkkpnajnksorlqmllnmunmlfgfkjaikhkifkj9aj9sjjkkegfjhpihhgbgn9aimmmbieregnereepccajk8dcggstsinnnnnntnkkkkaaaaoorrrrrjqnnnnmlkiiiiiithiiii9999jjjjjjjmjjjjjhkhninininhnhnhnhnpolkikikikikipkpkpkpknjrma9a9a9a9a9ggjanjjk9k9kflfnfojojojgojrjrjrjyvmememelglglglglflmnfnjnjnjnjnjnjupmhmlhlhlhgeemgw99bggihhbtFaaqrggggggwwwwggjmgopnn',reg34:'abhnmvoaeeiobfbhmmmmmmmmmmcdpqpktonoommqpalomuqsmsnmnpowonmghglkajliljgllabkaulkllfhgkirjijhchoabjnoncjftfhpftfeqddakm8ddhhuvukoooooovommmmaaaaqqssssslrppppnmljjjjjjvijjjjaaaaklkkkkkokkkkkiliojojojoioioioiorqnmjmjmjmjmjqlqlqlqlplsnaaaaaaaaaahhlbokkmamalgngogqlqlqlhqlskskskAxnfnfnfmhmhmhmhngnnpgpkpkpkpkpkpkwrninmjmjmjhffnhyaabhhjiicvIaasthhhhhhyyyyhhlohqqoo',reg35:'abiomwpbeeiobfbhmmmmmmmmmmcdprpktpnppmmrqblpmvqtntonnqoxponhhhmlajmjmkgmlablaullmmfhhljrjjjicipabkopockfughqfuffrddblm9edhhuvvkppppppwpmmmmbbbbrqtttttlsqqqqonljjjjjjwjkkkkaaaallllllloklllljljpjpjpjpjpjpjpjpsrnmkmkmkmkmkrmrmrmrmqltobababababaiilbpllmamamgngpgqlqlqliqltltltlByofofofnhnhnhnhnhnoqhqlqlqlqlqlqlxrojonjnjnjiffoizaachhjijcwJbbsuiiiiiizzzziiloiqrpp',reg36:'abionxqbffjpbfbinnnnnnnnnnddqsqlupoqpnnsqbmpnwrunupnoqpyqpohihnmbkmjmkhmmablavmmmmgihmjskkkidiqabloppdkgugiqfugfseebln9eeiivwwlppppppxqnnnnbbbbsruuuuumtqqqqpnmkkkkkkxjkkkkaaaammmmmmmplmmmmkmkpkpkpkqjqjqjqjptsonknknknknksmsmsmsmqmuobababababaiimbpllnananhohqhrmrmrmirmumumumCzpgpgpgninininiohopqhqmqmqmqmqmqmyspkpokokokiffoiAaaciikjkcxLbbtviiiiiiAAAAiimpirsqq',reg37:'acjpoyqbffjqcgcioooooooooodersrlvqpqqnotrbmqnxsvovqoprqzqpoiiinmbknknlhnnabmawnmnngiimktlkkjdjraclpqpdlgvhirgvggseebmo9feiiwxxlqqqqqqyqnnnnbbbbssvvvvvnurrrrponkkkkkkykllllaaaamnmmmmmqlmmmmknkqkqkqkqkqkqkqkqtspnlnlnlnlnltntntntnrnvpbababababajjmbqmmnananhphqhsnsnsnjsnvmvmvmDAqgqgqgoioioioipipprirmrmrmrmrmrmztpkpokokokjggpjBbbciikjkdyMbbuwjjjjjjBBBBjjnqjssrr',reg38:'bcjqozrbggkrcgcjoooooooooodestsmwrprrootsbnroxtwpvqppsqArqpijionblnlnminnbcmbxnnnnhjinkullljdjrbcmqrqdlhwhjsgwhgteebmo9feijxyymrrrrrrzroooobbbbttwwwwwnvssssqpnllllllzlmmmmbbbbnnnnnnnrmnnnnlnlrlrlrlrlrlrlrlrutpomomomomomtntntntnsnwqbbbbbbbbbbjjncrmmoboboiphritntntnjtnwnwnwnEBqhqhqhpjpjpjpjpipqsisnsnsnsnsnsnAuqlqplplpljggqjCbbdjjlkldzNccvxjjjjjjCCCCjjnrjttrr',reg40:'bdkrqBscgglsdhdkqqqqqqqqqqeftvtnysrtspqvtcospzuxqxsqrtsBsrqjkjpocmpmpnjpobcobzoopphkjomvmmmkektbdnrsreniyikthyihvffcnpagfjkzAAnssssssAtppppccccvuxxxxxowttttrqommmmmmAmnnnnbbbbooooooosnoooompmsmsmsmtmtmtmtmswvrpnpnpnpnpnvpvpvpvptoxrcbcbcbcbcbkkocsoopbpbpjrisiuououokuoxoxoxoHDshshshqkqkqkqkrjrrtjtotototototoBvrmrqmqmqmkhhrkEbbdkkmlmeBQccwykkkkkkEEEEkkoskuvtt',reg43:'cemtsEvdiinueielssssssssssfgvxvpAutvursxvdqurCwAsAustwuEvuslllrqdoqnqokqqcdpcBqqqqjllqnyonnmfmvceptuufojAjlwiAjixggdprbhgllBDCpuuuuuuDvrrrrddddxwAAAAAqzwwwwusqooooooDnooooccccqqqqqqqupqqqqnqnuououovnvnvnvnuyxtrororororoxqxqxqxqvqAtdcdcdcdcdcmmqdupprcrcrktkvkwqwqwqmwqAqAqAqKGujujujslslslsltlttvkwqwqwqwqwqwqEyunusnsnsnmiitmHccellomnfDUddzBmmmmmmHHHHmmqumwxvv',reg45:'denvtFweiiovejemttttttttttghxzxqCwuwwstzxerwsEyCtBvtuxvGwvummmsrdpsosplsrderdDrrsskmmrozpopngnwdequwvgpkCkmxjCkjzhheqtbihmmDEEqwwwwwwFwsssseeeeyyCCCCCrAxxxxvtrppppppFoppppddddrrrrrrrvqrrrrosowpwpwpwowowowowAyuspspspspspzszszszsxrCuededededednnrewrrsdsdslulwlyryryrnyrCrCrCrMIvkvkvktmtmtmtmumuvxlxrxrxrxrxrxrGzvovupupupnjjvnJddfmmpnofFWeeADnnnnnnJJJJnnrvnyzww',reg48:'dfpxvIyekkpyflfovvvvvvvvvvhizBzsEywyyuvBzftyuGAEvExvwzxJyxvnonuteruqurmutdfsdGttuulontqCrqqphpydfrwyxhrlFmozlFlkBiiesvcjinoGHHsyyyyyyIyuuuuffffBAEEEEEtDzzzzxvtrrrrrrIqrrrrddddtttttttysttttqtqyryryryqyqyqyqyCBwurururururBuBuBuBuztExfdfdfdfdfdootfyssududumwmymAtAtAtoAtEtEtEtPLxlxlxlvovovovownwxznztztztztztztJCxqxvqvqvqollxoMeegooqpqhI~ffDFooooooMMMMootyoAByy',reg51:'egqzxLAfllrAgmgpxxxxxxxxxxijBDBtHAyAAwxEBfvAwJCHxGzxyBAMAzxopowvfsvsvtovvegueIvvvvmpovrEsssqiqBegtyAzitmHnpBmHmmDjjfuwdkjppIKJtAAAAAAKAwwwwffffDCHHHHHvFBBBBzxvssssssKstttteeeevvvvvvvAtvvvvsvsAsAsAsAsAsAsAsAFDywtwtwtwtwtEvEvEvEvBvHzfefefefefeqqvgAuuwewewoynAoCvCvCvqCvHvHvHvSOzmzmzmxpxpxpxpyoyzBoBvBvBvBvBvBvMEzszxsxsxsqmmzqPeehppsqsiL~ggFIqqqqqqPPPPqqvAqCDBB'};
var INKT={hint22:\['acbbbbbcbbbcbccbbcccacbcbbdcbcccbbcbcccbccbccccbcbcbbcbbbbccbcbabbcbbbbbccaccccbcbcbbbbbbbcbdcbacbcbbdbcbcbbcbbbcbbbcbcbbccbbbbbbbbbbbbccccacaabcbbbbbbbccccbccbbbbbbbbbbbbac9abcbbbbbcbbbbbbcbbbbbbbbbbbbbbbcbbbcbcbcbcbcbbbbbbbbbccbb99aaa9aaccccbacccccccccccbbccccccbccbbbbbbbbcccccabbbbbbbbbbbbbbcbcbcbcbcbcbbbbbbcccccccaccaabcbbcbbcddbbcbbddedcdcccdccbcbcccc','afholrpehhkofieknjmmnmnmnnffnonmrnmmollnnfkmlqnpnqmlnnosmnmikimmekmjllkllefkeqllmljkjllqklkjfkoafkmnnfkirmonirjiphhflmehfmorrrmnnnnnnqmllllehhhpnpppppmpnnnnnnmkkkkkksjlllleghhlllllllomlllllmlnknkqmmjmjmjmjoqpollllllllllnlnlnlnlnlqnihhhhhggfeqlmimkklhleljlinjnlnlnlnnlplplplrtmjmjmilklklklknjnlnjnlnlnlnlnlnnsqnlnmkmkmkifikkveffijjllhtwggnrsntnunvvtuuumosoopp'],hint24:\['adcbbbbccbbccccbbdccacbcbbdcccccbbcbcccbcdbccccbcbcbbcbbbbcdbcbabbcbbbbbcdacdccbcbcbbcbbbbcbdcbadbcbbdbcbccbcbcbcbbbcbcbbccbbbbbbbbbbbbccccad9abcbbbbbbbccccbccbbbbbbbbbbbbad9abcbbbbbcbccccbcbbbbbbbbbbbbbbbcbbbcbcbcbcbcbbbbbbbbbccbb99aa99aaddddbaccccdcccdcdbbccccccbccbbbbbbbbcccccabbbbbbbbbbbbcbccccccccccccbbbbbccccccdaccaabccbcbccddbccbcddedcdccceccbcbcccc','afipmtqehhlqfjfkoknnononooggoqontpnnpmmpoflnmspqornmoopunonjljooflnkmmkmmfglfrmmnmjlkmmslmlkflpafknoofljtnpojtkiqiifmnfignqtttnpppppprnmmmmehhhrpqqqqqnqoooooonllllllukmmmmfhhhmmmmmmmqnmmmmmnmplplrnnknknknkprrpmmmmmmmmmmpmpmpmpmomsoiiiiiihhffrmnjnllmhmfmkmjokpmpmpmopmqmqmqmsvnjnjnjmlmkmlmkokomokomomomomomoousomonlnlnljgjllxfffjkjmmivyghotuovowowwuwwwnqtqqqq'],hint29:\['adcbcbcccbccccdbbdccadccbbeccddcbbcbcccbcdbccccbcbccccbbcbcdccbabbcbbbcbcdacdccbcbccbcbbcbccedcadbccbeccbdcccbcbdbbbcbdcbddbbbcbbbbbbbbccccad9bbcbbbbbbbccccbccbbbbbbbbbbbbad9abcbbbbbcbccccbcbbbbbbbbbbbbbbbcbbbcbcbcbcbcbbbbbbbbbccbb99a999abddddb9ccccdcccdcdbbccccccbccbbbbbbbbcccccacccccccccbcbccccccccccccccbbbbbccccccdaccaabccbccccedbcdcceeeededcdeccbcbdddd','agkspxufjjntglgnrmpqqqrqrqhhrtsqxsqqsppsrgnqpvsuqvqorrsyqrqlnkqqgoqmponopghogvoppplnmoovnonmgnsagnqrrgnlxqsrlxmktkkgoqgkhqtxxxqssssssvqppppfjjjusuuuuupurrrrrqqooooooymoooofjjjpoppppptpooooopososouqqmqmqmqmsvuspopopopopososososorpwrkkkjkkiiggvoqkqoopjpgpmplrmsososorsoupupupwzqlqlqlononononrmrornrorororororryvrorqnqnqnlhlooBggglmlopkADijrxzrzrArBBzABBptxtttt'],hint32:\['aecccbcccccdcddbbdddadccbbedcdddbbdbdddbdebddddbdbdcccbbcbcecdcabccbbbcbceaceccbcbccccbccbccedcaebccbecdbdccdbcbdccbcbdccddbbccbbbbbbbbddddae9bbdbbbbbbbccccbdccccccccbbbbbae9abcbbbbbdbccccbcbbcbcbcbbbbbbbbdbbbdbdbdbdbdbbbbbbbbbdcbb999999bbeeeeb9dccdedcdedebbdcdcdcbdcbbbbbbbbdcdcdaccccccccccccccccccccccccccbcbbbccccccdaddaacccbcccceebcdcceefededddfccbdbdddd','ahluqzwfkkpvhmgosnrrsrsssshisvtszusruqquthpsrytwsxsqstuAstrmolsshproqpoqqgipgxqrrqnooqqxpqpohouahortthpmzrusmznlvllhqsglirvzzzruuuuuuxrqqqqgkkkwtwwwwwrwtttttssppppppAoppppgkkjrqrrrrrvrqqqqqrqupupxsrorororouxwuqpqpqpqpqpuquququqtqyslllklljjhgxqslspprkrgrnrmtntqtqtqttqwrwrwryCsnsnsmqoqoqoqososqtotqtqtqtqtqttAxtqtrprprpmimppEghhmnmqqlCGjjtzBtCtDtEEBDEErvAvvvv']};
var ART={},ARTP={},ARTN=0,ARTDONE=0,ARTURLS=new Array(),ARTOK=false,FONTOK=false,ARTCB=null;
var FAM={reg:'GReg',bold:'GBold',hint:'GHint'};
var K4=4/3;
var G={s:1,ss:1,set:'1080',rw:1920,rh:1080,W:1920,H:1080,FW:1920,FH:1080,dx:0,dy:0,px0:0,py0:0,t:1,menu:0};
var NAVY='#26346e',WHITE='#ffffff',SOFT='#5a6aa6',INK='#1b2550',PALE='#d6e6ff';
var MC=document.createElement('canvas').getContext('2d');
var FMC={},INKC={};
function topic(p){ if(window.BYOND) BYOND.topic(p); }
function wsc(ctl,p){ if(window.BYOND) BYOND.winset(ctl,p); }
function dec(v){ try{ return decodeURIComponent(String(v).split('+').join(' ')); }catch(e){ return String(v); } }
function pyround(v){ var f=Math.floor(v), d=v-f; if(d>0.5) return f+1; if(d<0.5) return f; return (f%2===0)?f:f+1; }
function ptrunc(v){ return (v<0)?Math.ceil(v):Math.floor(v); }
function fdiv(a,b){ return Math.floor(a/b); }
function artStd(s){ s=s.split('-').join('+').split('_').join('/'); while(s.length%4) s+='='; return s; }
function artStart(n){ var i; for(i=0;i<ARTURLS.length;i++) URL.revokeObjectURL(ARTURLS\[i]); ARTURLS=new Array(); ART={}; ARTP={}; ARTN=+n; ARTDONE=0; ARTOK=false; FONTOK=false; if(ARTN===0){ ARTOK=true; FONTOK=true; artFire(); } }
function artBegin(id){ ARTP\[id]=new Array(); }
function artAdd(id,s){ if(!ARTP\[id]) ARTP\[id]=new Array(); ARTP\[id].push(s); }
function artBytes(id){ var b=atob(artStd(ARTP\[id].join(''))), n=b.length, u=new Uint8Array(n), i; for(i=0;i<n;i++) u\[i]=b.charCodeAt(i); delete ARTP\[id]; return u; }
function artEnd(id){
 var u=artBytes(id);
 if(id.indexOf('font_')===0){
  var role=id.substring(5), ff=new FontFace(FAM\[role]||role,u.buffer,{style:'normal',weight:'400'});
  ff.load().then(function(f){ document.fonts.add(f); ARTDONE++; artFire(); },function(){ ARTDONE++; artFire(); });
  return;
 }
 var url=URL.createObjectURL(new Blob(\[u],{type:'image/png'})), im=new Image();
 ARTURLS.push(url); im.src=url;
 im.decode().then(function(){ ART\[id]={url:url,im:im,w:im.naturalWidth,h:im.naturalHeight}; ARTDONE++; artFire(); },function(){ ARTDONE++; artFire(); });
}
function artDone(){ artFire(); }
function artFire(){ if(ARTDONE<ARTN) return; ARTOK=true; FONTOK=true; FMC={}; INKC={}; PREM={}; NINEC={}; if(ARTCB) ARTCB(); }
function setGeo(g){ var k; for(k in g) G\[k]=g\[k]; G.ss=(G.set==='1440')?K4:1; }
function sz(v){ return (G.set==='1440')?Math.round(v*K4):v; }
function fxa(x){ return Math.round(pyround(x+G.dx)*G.ss); }
function fya(y){ return Math.round(pyround(y+G.dy)*G.ss); }
function fpx(px){ return Math.max(1,Math.round(px*G.ss)); }
function fm(role,size){
 var k=role+size; if(FMC\[k]) return FMC\[k];
 MC.font=size+'px '+FAM\[role]; var m=MC.measureText('H');
 FMC\[k]={asc:m.fontBoundingBoxAscent,desc:m.fontBoundingBoxDescent,ca:m.actualBoundingBoxAscent,cd:m.actualBoundingBoxDescent};
 return FMC\[k];
}
var CHI=null;
function chIndex(){ if(CHI) return CHI; CHI={}; var i; for(i=0;i<MET_CH.length;i++) CHI\[MET_CH\[i]]=i; return CHI; }
function b62(c){ var k=c.charCodeAt(0); if(k>=48&&k<=57) return k-48; if(k>=97&&k<=122) return k-87; return k-29; }
function advOf(role,size,code){ var t=ADV\[role+size], i=chIndex()\[code]; if(t!==undefined&&i!==undefined&&t.charAt(i)!=='~') return b62(t.charAt(i)); MC.font=size+'px '+FAM\[role]; return MC.measureText(String.fromCharCode(code)).width; }
function twf(t,role,px,track){
 var size=fpx(px), w=0, i; t=String(t);
 for(i=0;i<t.length;i++) w+=advOf(role,size,t.charCodeAt(i));
 if(track) w+=track*G.ss*Math.max(0,t.length-1);
 return w;
}
function twb(t,role,px,track){ var size=fpx(px); MC.font=size+'px '+FAM\[role]; t=String(t); return MC.measureText(t).width+(track?track*G.ss*Math.max(0,t.length-1):0); }
function width(t,role,px,track){ return twf(t,role,px,track)/G.ss; }
function inkf(t,role,px){
 var size=fpx(px), k=role+size+'|'+t; if(INKC\[k]) return INKC\[k];
 var tb=INKT\[role+size], ci=chIndex(), n=t.length, i, ok=!!tb&&n>0, a=0;
 for(i=0;ok&&i<n;i++){ if(ci\[t.charCodeAt(i)]===undefined) ok=false; }
 if(ok&&(tb\[0].charAt(ci\[t.charCodeAt(0)])==='~'||tb\[1].charAt(ci\[t.charCodeAt(n-1)])==='~')) ok=false;
 if(ok){ for(i=0;i<n-1;i++) a+=advOf(role,size,t.charCodeAt(i)); INKC\[k]=\[b62(tb\[0].charAt(ci\[t.charCodeAt(0)]))-10,a+b62(tb\[1].charAt(ci\[t.charCodeAt(n-1)]))-10]; return INKC\[k]; }
 var pad=12, c=document.createElement('canvas'), x;
 MC.font=size+'px '+FAM\[role];
 c.width=Math.ceil(MC.measureText(t).width)+2*pad+12; c.height=size*2+2*pad;
 x=c.getContext('2d'); x.font=size+'px '+FAM\[role]; x.textBaseline='top'; x.fillStyle='#fff'; x.fillText(t,pad,pad);
 var d=x.getImageData(0,0,c.width,c.height).data, w=c.width, h=c.height, x0=-1, x1=-1, j;
 for(i=0;i<w;i++){ for(j=0;j<h;j++){ if(d\[(j*w+i)*4+3]>=100){ if(x0<0) x0=i; x1=i; break; } } }
 INKC\[k]=(x0<0)?\[0,0]:\[x0-pad,x1+1-pad];
 return INKC\[k];
}
function wrap(t,room,px,role){
 var lines=new Array(), cur='', words=String(t).split(' '), i, trial;
 for(i=0;i<words.length;i++){ trial=cur?(cur+' '+words\[i]):words\[i]; if(width(trial,role,px)>room&&cur){ lines.push(cur); cur=words\[i]; } else cur=trial; }
 if(cur) lines.push(cur);
 return lines;
}
function textLines(t,room,px,role){
 var out=new Array(), paras=String(t).split(String.fromCharCode(10)), i, j, w;
 for(i=0;i<paras.length;i++){ var p=paras\[i].trim(); if(!p){ out.push(''); continue; } w=wrap(p,room,px,role||'reg'); for(j=0;j<w.length;j++) out.push(w\[j]); }
 while(out.length&&!out\[out.length-1]) out.pop();
 return out;
}
function fitPx(t,role,px,room,floor){ while(px>floor&&width(t,role,px)>room) px-=2; return px; }
function el(tag,cls){ var d=document.createElement(tag); if(cls) d.className=cls; return d; }
function clear(n){ while(n.firstChild) n.removeChild(n.firstChild); }
function mkc(w,h){ var c=el('canvas','a'); c.width=Math.max(1,w); c.height=Math.max(1,h); return c; }
function raw(n){ var a=ART\[n]; return a?a.im:null; }
function lo(n){ return LO\[n]||\[1,1]; }
function cvRaw(n){ var im=raw(n), c; if(!im) return mkc(1,1); c=mkc(im.naturalWidth,im.naturalHeight); c.getContext('2d').drawImage(im,0,0); return c; }
function halvesC(im,w){
 var sw=im.naturalWidth, sh=im.naturalHeight, lw=Math.floor(w/2), c=mkc(w,sh), x=c.getContext('2d');
 x.drawImage(im,0,0,lw,sh,0,0,lw,sh); x.drawImage(im,sw-(w-lw),0,w-lw,sh,lw,0,w-lw,sh);
 return c;
}
function fitC(n,wr){ var im=raw(n); if(!im) return mkc(1,1); if(wr===lo(n)\[0]) return cvRaw(n); return halvesC(im,sz(wr)); }
function longerC(n,wr,a,b){
 var im=raw(n); if(!im) return mkc(1,1);
 if(wr<=lo(n)\[0]) return fitC(n,wr);
 var w=sz(wr), aa=sz(a), bb=sz(b), sw=im.naturalWidth, sh=im.naturalHeight, mid=Math.floor((aa+bb)/2), c=mkc(w,sh), x=c.getContext('2d'), i;
 x.drawImage(im,0,0,mid,sh,0,0,mid,sh);
 for(i=mid;i<mid+w-sw;i++) x.drawImage(im,mid,0,1,sh,i,0,1,sh);
 x.drawImage(im,mid,0,sw-mid,sh,mid+w-sw,0,sw-mid,sh);
 return c;
}
function tallC(n,hr,e){
 var im=raw(n); if(!im) return mkc(1,1);
 var th=sz(hr), ee=sz(e), sw=im.naturalWidth, sh=im.naturalHeight, cc=ee+Math.floor((sh-2*ee)/2), c=mkc(sw,th), x=c.getContext('2d'), i;
 x.drawImage(im,0,0,sw,cc,0,0,sw,cc);
 for(i=0;i<th-sh+1;i++) x.drawImage(im,0,cc,sw,1,0,cc+i,sw,1);
 x.drawImage(im,0,cc+1,sw,sh-cc-1,0,th-sh+cc+1,sw,sh-cc-1);
 return c;
}
function tintC(n,hex){
 var c=cvRaw(n), x=c.getContext('2d'), d=x.getImageData(0,0,c.width,c.height), a=d.data, r=parseInt(hex.substring(1,3),16), g=parseInt(hex.substring(3,5),16), b=parseInt(hex.substring(5,7),16), i, t;
 for(i=0;i<a.length;i+=4){ t=a\[i]*r+128; a\[i]=((t>>8)+t)>>8; t=a\[i+1]*g+128; a\[i+1]=((t>>8)+t)>>8; t=a\[i+2]*b+128; a\[i+2]=((t>>8)+t)>>8; }
 x.putImageData(d,0,0);
 return c;
}
function bicK(x){ var a=-0.5; x=Math.abs(x); if(x<1) return ((a+2)*x-(a+3))*x*x+1; if(x<2) return (((x-5)*x+8)*x-4)*a; return 0; }
function coeffs(inSize,outSize){
 var scale=inSize/outSize, fs=Math.max(scale,1), sup=2*fs, ss=1/fs, out=new Array(), xx, center, xmin, xmax, x, w, ww, k;
 for(xx=0;xx<outSize;xx++){
  center=(xx+0.5)*scale; ww=0; xmin=Math.trunc(center-sup+0.5); if(xmin<0) xmin=0; xmax=Math.trunc(center+sup+0.5); if(xmax>inSize) xmax=inSize; xmax-=xmin; k=new Array(xmax);
  for(x=0;x<xmax;x++){ w=bicK((x+xmin-center+0.5)*ss); k\[x]=w; ww+=w; }
  for(x=0;x<xmax;x++){ if(ww!==0) k\[x]/=ww; k\[x]=(k\[x]<0)?Math.trunc(k\[x]*4194304-0.5):Math.trunc(k\[x]*4194304+0.5); }
  out.push({m:xmin,k:k});
 }
 return out;
}
function clip8(v){ v=Math.floor(v/4194304); return (v<0)?0:((v>255)?255:v); }
function resampleH(src,sw,sh,dw){
 var cf=coeffs(sw,dw), out=new Uint8ClampedArray(dw*sh*4), y, x, i, c, s, o, k, m;
 for(y=0;y<sh;y++){ for(x=0;x<dw;x++){ k=cf\[x].k; m=cf\[x].m; for(c=0;c<4;c++){ s=2097152; for(i=0;i<k.length;i++) s+=src\[(y*sw+m+i)*4+c]*k\[i]; out\[(y*dw+x)*4+c]=clip8(s); } } }
 return out;
}
function resampleV(src,sw,sh,dh){
 var cf=coeffs(sh,dh), out=new Uint8ClampedArray(sw*dh*4), y, x, i, c, s, k, m;
 for(y=0;y<dh;y++){ k=cf\[y].k; m=cf\[y].m; for(x=0;x<sw;x++){ for(c=0;c<4;c++){ s=2097152; for(i=0;i<k.length;i++) s+=src\[((m+i)*sw+x)*4+c]*k\[i]; out\[(y*sw+x)*4+c]=clip8(s); } } }
 return out;
}
function uniform(a){ var i; for(i=4;i<a.length;i+=4){ if(a\[i]!==a\[0]||a\[i+1]!==a\[1]||a\[i+2]!==a\[2]||a\[i+3]!==a\[3]) return false; } return true; }
function pilStretch(a,sw,sh,dw,dh){
 if(sw===dw&&sh===dh) return a;
 if(uniform(a)){ var o=new Uint8ClampedArray(dw*dh*4), i; for(i=0;i<o.length;i+=4){ o\[i]=a\[0]; o\[i+1]=a\[1]; o\[i+2]=a\[2]; o\[i+3]=a\[3]; } return o; }
 var t=a, w=sw;
 if(dw!==sw){ t=resampleH(t,sw,sh,dw); w=dw; }
 if(dh!==sh) t=resampleV(t,w,sh,dh);
 return t;
}
function premul(d){ var o=new Uint8ClampedArray(d.length), i, a, t; for(i=0;i<d.length;i+=4){ a=d\[i+3]; t=d\[i]*a+128; o\[i]=((t>>8)+t)>>8; t=d\[i+1]*a+128; o\[i+1]=((t>>8)+t)>>8; t=d\[i+2]*a+128; o\[i+2]=((t>>8)+t)>>8; o\[i+3]=a; } return o; }
function unpremul(d){ var i, a; for(i=0;i<d.length;i+=4){ a=d\[i+3]; if(a!==255&&a!==0){ d\[i]=Math.min(255,Math.floor(255*d\[i]/a)); d\[i+1]=Math.min(255,Math.floor(255*d\[i+1]/a)); d\[i+2]=Math.min(255,Math.floor(255*d\[i+2]/a)); } } return d; }
var PREM={};
function premOf(n){ if(PREM\[n]) return PREM\[n]; var c=cvRaw(n); PREM\[n]={w:c.width,h:c.height,d:premul(c.getContext('2d').getImageData(0,0,c.width,c.height).data)}; return PREM\[n]; }
function cropA(src,sw,x0,y0,w,h){ var o=new Uint8ClampedArray(Math.max(0,w*h*4)), y; for(y=0;y<h;y++) o.set(src.subarray(((y0+y)*sw+x0)*4,((y0+y)*sw+x0+w)*4),y*w*4); return o; }
var NINEC={};
function nineD(n,wr,hr,l,t,r,b){
 var W=sz(wr), H=sz(hr), key=n+'|'+W+'|'+H+'|'+G.set, c=mkc(W,H);
 if(!ART\[n]) return c;
 if(!NINEC\[key]){
  var P=premOf(n), sw=P.w, sh=P.h, L=sz(l), T=sz(t), R=sz(r), B=sz(b), out=new Uint8ClampedArray(W*H*4), xs=\[\[0,L,0,L],\[L,sw-R,L,W-R],\[sw-R,sw,W-R,W]], ys=\[\[0,T,0,T],\[T,sh-B,T,H-B],\[sh-B,sh,H-B,H]], i, j, y, piece, pw, ph;
  for(i=0;i<3;i++){ for(j=0;j<3;j++){
   var sx0=xs\[i]\[0], sx1=xs\[i]\[1], dx0=xs\[i]\[2], dx1=xs\[i]\[3], sy0=ys\[j]\[0], sy1=ys\[j]\[1], dy0=ys\[j]\[2], dy1=ys\[j]\[3];
   pw=dx1-dx0; ph=dy1-dy0; if(pw<=0||ph<=0||sx1<=sx0||sy1<=sy0) continue;
   piece=pilStretch(cropA(P.d,sw,sx0,sy0,sx1-sx0,sy1-sy0),sx1-sx0,sy1-sy0,pw,ph);
   for(y=0;y<ph;y++) out.set(piece.subarray(y*pw*4,(y+1)*pw*4),((dy0+y)*W+dx0)*4);
  } }
  NINEC\[key]=unpremul(out);
 }
 var x=c.getContext('2d'), id=x.createImageData(W,H); id.data.set(NINEC\[key]); x.putImageData(id,0,0);
 return c;
}
function faceBox(c){
 var x=c.getContext('2d'), w=c.width, h=c.height, d=x.getImageData(0,0,w,h).data, cx=Math.floor(w/2), cy=Math.floor(h/2), f=\[d\[(cy*w+cx)*4],d\[(cy*w+cx)*4+1],d\[(cy*w+cx)*4+2]];
 function same(px,py){ var o=(py*w+px)*4; return Math.max(Math.abs(d\[o]-f\[0]),Math.abs(d\[o+1]-f\[1]),Math.abs(d\[o+2]-f\[2]))<=18; }
 var l=cx, r=cx, t=cy, b=cy;
 while(l-1>=0&&same(l-1,cy)) l--; while(r+1<w&&same(r+1,cy)) r++; while(t-1>=0&&same(cx,t-1)) t--; while(b+1<h&&same(cx,b+1)) b++;
 return \[l,t,r+1,b+1];
}
function Layer(host,ox,oy){ this.host=host; this.ox=ox; this.oy=oy; }
Layer.prototype.put=function(c,x,y){ c.style.left=(fxa(x)-this.ox)+'px'; c.style.top=(fya(y)-this.oy)+'px'; this.host.appendChild(c); return c; };
Layer.prototype.putF=function(c,xf,yf){ c.style.left=(xf-this.ox)+'px'; c.style.top=(yf-this.oy)+'px'; this.host.appendChild(c); return c; };
Layer.prototype.text=function(t,x,cy,px,role,color,align,w,track,stroke){
 t=String(t); role=role||'reg'; var size=fpx(px), tw=twb(t,role,px,track), x0=(x+G.dx)*G.ss;
 if(align==='center') x0+=w*G.ss/2-tw/2; else if(align==='right') x0+=w*G.ss-tw;
 var m=fm(role,size), base=(cy+G.dy)*G.ss+(m.ca-m.cd)/2, top=base-m.asc, sp, sk;
 function mk(){ var s=el('span','t'); s.textContent=t; s.style.font=size+'px '+FAM\[role]; s.style.lineHeight=(m.asc+m.desc)+'px'; s.style.left=(x0-this.ox)+'px'; s.style.top=(top-this.oy)+'px'; if(track) s.style.letterSpacing=(track*G.ss)+'px'; return s; }
 if(stroke){ sk=mk.call(this); sk.style.color=stroke; sk.style.webkitTextStroke=(2*Math.max(1,Math.round(2*G.ss)))+'px '+stroke; this.host.appendChild(sk); }
 sp=mk.call(this); sp.style.color=color||WHITE; this.host.appendChild(sp);
 if(sk){ sp.stroke=sk; }
 return sp;
};
function keyPiece(k){
 var g={Left:String.fromCharCode(8592),Right:String.fromCharCode(8594),Up:String.fromCharCode(8593),Down:String.fromCharCode(8595)};
 if(k==='Enter'||k==='Esc'||k==='Ctrl') return {n:'key_'+k.toLowerCase(),letter:null};
 return {n:'key_sq',letter:g\[k]||k};
}
var HF={band:'hintband',bandX:1271,bandY:1012,right:1896,cy:1033,kg:9,pg:32,sg:8,inset:2};
var LETTER_ROW={'1080':18.5,'1440':25.0};
function hintDraws(L,sdx,pairs,stroke){
 var sc=G.ss, kg=Math.round(HF.kg*sc), pg=Math.round(HF.pg*sc), sg=Math.round(HF.sg*sc), cur=Math.round((HF.right+sdx)*sc)-Math.round(HF.inset*sc), ops=new Array(), first=HF.right, p, i, j, parts, ink, right, placed, kp, gw, kx, lf, q;
 for(p=pairs.length-1;p>=0;p--){
  ink=inkf(pairs\[p]\[1],'hint',24); right=cur-(ink\[1]-ink\[0])-kg; placed=new Array(); parts=pairs\[p]\[0].split('+');
  for(j=parts.length-1;j>=0;j--){ kp=keyPiece(parts\[j]); gw=sz(lo(kp.n)\[0]); kx=pyround((right-gw)/sc-sdx); lf=(sc===1)?(kx+sdx):Math.round((kx+sdx)*sc); placed.push({kp:kp,kx:kx,lf:lf,gw:gw}); right=lf-sg; }
  q=placed\[0]; ops.push({k:'text',t:pairs\[p]\[1],x:(q.lf+q.gw+kg-ink\[0])/sc-sdx});
  for(i=0;i<placed.length;i++) ops.push({k:'key',kp:placed\[i].kp,x:placed\[i].kx,lf:placed\[i].lf,gw:placed\[i].gw});
  q=placed\[placed.length-1]; cur=q.lf-pg; first=q.kx;
 }
 return {ops:ops,first:first};
}
function drawHints(L,sdx,sdy,pairs,stroke){
 var r=hintDraws(L,sdx,pairs,stroke), i, o, ox=G.dx, oy=G.dy, kh, c, sp, out=new Array();
 G.dx=sdx; G.dy=sdy;
 for(i=0;i<r.ops.length;i++){
  o=r.ops\[i];
  if(o.k==='text'){ sp=L.text(o.t,o.x,HF.cy,24,'hint',WHITE,'left',0,0,stroke); out.push(sp); if(sp.stroke) out.push(sp.stroke); continue; }
  kh=lo(o.kp.n)\[1]; c=L.put(cvRaw(o.kp.n),o.x,HF.cy-Math.floor(kh/2)); out.push(c);
  if(o.kp.letter){ var tf=fya(HF.cy-Math.floor(kh/2)), mid=o.lf+o.gw/2, size=fpx(22), m=fm('hint',size), ink=inkf(o.kp.letter,'hint',22), s2=el('span','t'); s2.textContent=o.kp.letter; s2.style.font=size+'px '+FAM.hint; s2.style.color='#091538'; s2.style.lineHeight=(m.asc+m.desc)+'px'; s2.style.left=(mid-(ink\[0]+ink\[1])/2-L.ox)+'px'; s2.style.top=(tf+LETTER_ROW\[G.set]+(m.ca-m.cd)/2-m.asc-L.oy)+'px'; L.host.appendChild(s2); out.push(s2); }
 }
 G.dx=ox; G.dy=oy;
 return {els:out,first:r.first};
}
function animateEl(e,frames,ms,ease,delay){ try{ return e.animate(frames,{duration:ms,easing:ease||'linear',delay:delay||0,fill:'both'}); }catch(err){ return null; } }
var EASE={cubicOut:'cubic-bezier(0.215,0.61,0.355,1)',quadIn:'cubic-bezier(0.55,0.085,0.68,0.53)',quadOut:'cubic-bezier(0.25,0.46,0.45,0.94)',backOut:'cubic-bezier(0.175,0.885,0.32,1.275)',sine:'cubic-bezier(0.445,0.05,0.55,0.95)',lin:'linear'};

var WID=[id], CTL='mapwindow.sheetoverlay'+WID;
var SH={inset:36,shadow:9,head:72,subH:34,filterH:72,rowsIn:40,closeGap:30,bottomPad:46,pitch:40,secGap:34,colW:120,edge:18,docPitch:36,docH1Gap:22,docH2Gap:26,bulletHang:16,scrollGap:28,scrollW:8,rowH:60,rowPitch:64,rowTextX:26,btnW:291,btnH:74,btnGap:75,dockRight:1880,top:110,cascade:24,winSlice:\[52,78,63,37]};
var ROWMAX=569, ROWPLAIN=\[11,565], BRKPLAIN=\[32,571], PILLPLAIN=\[40,460], PILLH=53;
var root=document.getElementById('root');
var O=null, ROWS=\[], PEND=null, PENDROWS=null, DOCBUF='', SEQ=0, KEY='', CUR=null, FIRST=0, SEL=-1, FILT='', VIS=\[], LOWER=\[], SORT={c:-1,d:1}, PAN={x:0,y:0}, DRAG=null, RSZ=null, SIZE=null, SHOWN=false, HOLD=false, ONCLOSE='', IFR=null;
var ABBR=\['HP','EN','MP','RP','RPP','AFK','DMG','ID','OOC','IC','BP','UI','NPC','PVP','XP','KO','SP','OK'];
var SMALLW=\['a','an','the','and','or','of','to','in','for','with','vs.','on','at','by'];
function tc(s){
 s=txt(s); if(s.toUpperCase()!==s||s.toLowerCase()===s) return s;
 var w=s.split(' '), i, x, lw;
 for(i=0;i<w.length;i++){ x=w\[i]; if(!x) continue; if(ABBR.indexOf(x)>=0) continue; lw=x.toLowerCase(); if(i>0&&SMALLW.indexOf(lw)>=0){ w\[i]=lw; continue; } w\[i]=x.charAt(0)+lw.substring(1); }
 return w.join(' ');
}
function topic(p){ p.w=WID; if(window.BYOND) BYOND.topic(p); }
function txt(x){ return (x===undefined||x===null)?'':String(x); }
function textRight(w){ return w-SH.shadow-SH.inset; }
function rowsBegin(){ PENDROWS=new Array(); }
function rowsAdd(j){ if(!PENDROWS) PENDROWS=new Array(); var a=null, i; try{ a=JSON.parse(dec(j)); }catch(e){ a=null; } if(a&&a.length){ for(i=0;i<a.length;i++) PENDROWS.push(a\[i]); } }
function docBegin(){ DOCBUF=''; }
function docAdd(j){ DOCBUF+=dec(j); }
function rowC(w,state){ var n=(state==='on')?'row_on':'row_idle'; if(w<=ROWMAX) return fitC(n,w); return longerC(n,w,ROWPLAIN\[0],ROWPLAIN\[1]); }
function brkC(w){ if(w<=ROWMAX) return fitC('row_brk',w+35); return longerC('row_brk',w+35,BRKPLAIN\[0],BRKPLAIN\[1]); }
function scrollbar(L,x,y,h,start,size){ var tr=tallC('scr_track',h,4); L.put(tr,x,y); var th=Math.max(lo('scr_thumb')\[1],pyround((h+4)*size)), ty=y-2+pyround((h+4-th)*start), bar=tallC('scr_thumb',th,6); L.putF(bar,fxa(x)-Math.floor((bar.width-tr.width+1)/2),fya(ty)); }
function tableHeight(rows){ var h=0, first=true, i; for(i=0;i<rows.length;i++){ if(rows\[i].sec!==undefined) h+=(first?0:SH.secGap)+SH.pitch; else h+=SH.pitch; first=false; } return h; }
function docBlocks(html){
 var d=new DOMParser().parseFromString('<body>'+html+'</body>','text/html'), out=new Array(), cur='';
 function flush(){ var t=cur.split(String.fromCharCode(10)).join(' ').trim(); if(t) out.push(\['p',t]); cur=''; }
 function walk(n){
  var i, tag;
  for(i=0;i<n.childNodes.length;i++){
   var c=n.childNodes\[i];
   if(c.nodeType===3){ cur+=c.nodeValue; continue; }
   if(c.nodeType!==1) continue;
   tag=c.tagName.toLowerCase();
   if(tag==='script'||tag==='style') continue;
   if(tag==='h1'){ flush(); out.push(\['h1',c.textContent]); continue; }
   if(tag==='h2'||tag==='h3'||tag==='h4'){ flush(); out.push(\['h2',c.textContent]); continue; }
   if(tag==='li'){ flush(); out.push(\['li',c.textContent]); continue; }
   if(tag==='br'){ flush(); continue; }
   if(tag==='p'||tag==='div'||tag==='ul'||tag==='ol'||tag==='table'||tag==='tr'){ flush(); walk(c); flush(); continue; }
   walk(c);
  }
 }
 walk(d.body); flush();
 return out;
}
function docLines(blocks,w){
 var out=new Array(), i, j, k, t, ls;
 for(i=0;i<blocks.length;i++){
  k=blocks\[i]\[0]; t=String(blocks\[i]\[1]).split(String.fromCharCode(10)).join(' ').split('  ').join(' ').trim();
  if(k==='h1'){ out.push(\['h1',t,58]); out.push(\['gap','',SH.docH1Gap]); }
  else if(k==='h2'){ out.push(\['gap','',SH.docH2Gap]); out.push(\['h2',t,30]); }
  else if(k==='li'){ ls=wrap(t,w-SH.edge,24,'reg'); for(j=0;j<ls.length;j++) out.push(\[(j===0)?'li':'lc',ls\[j],SH.docPitch]); }
  else { ls=wrap(t,w-SH.edge,24,'reg'); for(j=0;j<ls.length;j++) out.push(\['p',ls\[j],SH.docPitch]); out.push(\['gap','',10]); }
 }
 return out;
}
function docHeight(lines){ var h=0, i; for(i=0;i<lines.length;i++) h+=lines\[i]\[2]; return h; }
function plan(w,h){
 var inner=textRight(w)-SH.inset, top=71+SH.head+(O.sub?SH.subH:0), mode=O.mode, p={inner:inner,mode:mode}, room;
 if(mode==='rows'&&O.filt) top+=SH.filterH;
 room=h-top-SH.closeGap-SH.btnH-SH.bottomPad-footRows()*(SH.btnH+20);
 var sw=SH.scrollGap+SH.scrollW;
 if(mode==='rows'){ var n=VIS.length; p.vis=Math.max(1,Math.min(Math.max(1,ROWS.length),fdiv(room+(SH.rowPitch-SH.rowH),SH.rowPitch))); p.viewH=p.vis*SH.rowPitch-(SH.rowPitch-SH.rowH); p.scroll=n>p.vis; }
 else if(mode==='table'){ p.full=tableHeight(VIS.map(function(i){ return ROWS\[i]; })); p.viewH=Math.max(SH.pitch,Math.min(p.full,fdiv(room,SH.pitch)*SH.pitch)); p.scroll=p.full>p.viewH; }
 else { p.lines=docLines(O.blocks,inner-sw); p.full=docHeight(p.lines); p.viewH=Math.max(SH.docPitch,Math.min(p.full,fdiv(room,SH.docPitch)*SH.docPitch)); p.scroll=p.full>p.viewH; }
 p.top=top; p.h=top+p.viewH+SH.closeGap+SH.btnH+SH.bottomPad+footRows()*(SH.btnH+20);
 return p;
}
function footRows(){ var a=O&&O.actions?O.actions.length:0; return Math.max(0,Math.ceil((a+1)/2)-1); }
function sheetW(){
 if(SIZE) return SIZE.w;
 if(O.sw) return +O.sw;
 var m=O.mode, need=620, i, r, nw, vw;
 if(m==='rows'){ for(i=0;i<ROWS.length&&i<400;i++){ r=ROWS\[i]; nw=width(clip(txt(r.n)),'reg',24); vw=width(clip(txt(r.v)),r.vh?'bold':'reg',24); need=Math.max(need,nw+vw+2*SH.rowTextX+24+SH.rowsIn+SH.inset*2+SH.shadow+SH.scrollGap+SH.scrollW+8); } }
 else if(m==='table'){ var nc=Math.max(1,(O.cols||\[]).length-1), tw=0; for(i=0;i<ROWS.length&&i<400;i++){ r=ROWS\[i]; if(r.sec===undefined) tw=Math.max(tw,width(clip(txt(r.t)+(r.tn?' '+txt(r.tn):'')),'reg',24)); } need=Math.max(need,tw+24+nc*SH.colW+SH.edge+SH.inset*2+SH.shadow+SH.scrollGap+SH.scrollW); }
 else need=740;
 return Math.min(1100,Math.max(620,Math.ceil(need)));
}
function clip(t){ t=String(t); return (t.length>200)?t.substring(0,200):t; }
function sheetMaxH(y){ return G.rh-(146+12+36+14)-G.dy-y; }
function build(){
 var w=sheetW(), cas=(+O.cas)||0, x=SH.dockRight-w-cas*SH.cascade, y=SH.top+cas*SH.cascade, hmax=Math.min(SIZE?SIZE.h:860,sheetMaxH(y)), p=plan(w,hmax), hh=p.h;
 var grp=el('div','a grp'), L=new Layer(grp,fxa(x),fya(y)), left=x+SH.inset, hy=y+71, inner=p.inner, i;
 grp.style.left=fxa(x)+'px'; grp.style.top=fya(y)+'px';
 L.put(nineD('win',w,hh,SH.winSlice\[0],SH.winSlice\[1],SH.winSlice\[2],SH.winSlice\[3]),x,y);
 var bar=cvRaw('winbar'); L.putF(bar,fxa(x+9),fya(y+4)+((G.set==='1440')?1:0)); bar.className+=' hit bar';
 L.text(tc(O.tab)||'Sheet',x+SH.inset,y+29,24,'bold',WHITE,'left',0,1);
 var badge=O.badge, room=inner-18-(badge?(Math.max(width(badge\[1],'bold',38),width(badge\[0],'bold',16,1))+30):0), tpx=fitPx(txt(O.title),'bold',38,room,24), rl=lo('dbrule');
 L.put(fitC('dbrule',Math.min(rl\[0],inner+8)),left-8,hy+SH.head-rl\[1]-4);
 L.text(txt(O.title),left+18,hy+fdiv(SH.head,2)-6,tpx,'bold',NAVY);
 if(badge){ L.text(tc(badge\[0]),left,hy+10,16,'bold',SOFT,'right',inner,1); L.text(badge\[1],left,hy+fdiv(SH.head,2)+4,38,'bold',NAVY,'right',inner); }
 var yy=hy+SH.head;
 if(O.sub){ L.text(txt(O.sub),left+SH.edge,yy+fdiv(SH.subH,2)-2,18,'reg',SOFT); yy+=SH.subH; }
 var parts={L:L,x:x,y:y,w:w,h:hh,p:p,grp:grp};
 if(p.mode==='rows'&&O.filt){ var fx=left+SH.rowsIn, fw=inner-SH.rowsIn; L.put(longerC('pill',fw,PILLPLAIN\[0],PILLPLAIN\[1]),fx,yy+fdiv(SH.rowH-PILLH,2)); var inp=el('input','in fld flt'); var size=fpx(24), m=fm('reg',size), base=(yy+30+G.dy)*G.ss+(m.ca-m.cd)/2; inp.type='text'; inp.setAttribute('autocomplete','off'); inp.setAttribute('spellcheck','false'); inp.placeholder='Type to filter'; inp.style.font=size+'px '+FAM.reg; inp.style.color=NAVY; inp.style.left=((fx+26+G.dx)*G.ss-L.ox)+'px'; inp.style.top=(base-m.asc-L.oy)+'px'; inp.style.width=((fw-56)*G.ss)+'px'; inp.style.height=(m.asc+m.desc)+'px'; inp.value=FILT; grp.appendChild(inp); parts.filter=inp; yy+=SH.filterH; }
 var top=y+p.top, view=el('div','a clip');
 parts.top=top; parts.left=left;
 view.style.left=(fxa(left-(p.mode==='rows'?0:0))-L.ox)+'px'; view.style.top=(fya(top)-L.oy)+'px';
 grp.appendChild(view); parts.view=view;
 var by=top+p.viewH+SH.closeGap, labels=new Array(), bx=x+fdiv(w-SH.shadow,2), acts=O.actions||new Array();
 for(i=0;i<acts.length;i++) labels.push(\[txt(acts\[i]\[0]),txt(acts\[i]\[1])]);
 labels.push(\['Close','']);
 parts.btns=new Array();
 for(i=0;i<labels.length;i++){
  var row=Math.floor(i/2), inRow=Math.min(2,labels.length-row*2), col=i%2, xs=(inRow===1)?\[bx-fdiv(SH.btnW,2)]:\[bx-fdiv(2*SH.btnW+SH.btnGap,2),bx-fdiv(2*SH.btnW+SH.btnGap,2)+SH.btnW+SH.btnGap], bxx=xs\[col], byy=by+row*(SH.btnH+20);
  var c=L.put(cvRaw('btn_idle'),bxx,byy), fb=faceBox(c), t=L.text(labels\[i]\[0],bxx,byy+35,24,'bold',NAVY,'center',SH.btnW), tw=twb(labels\[i]\[0],'bold',24), mm=fm('bold',fpx(24));
  t.style.left=(fxa(bxx)-L.ox+(fb\[0]+fb\[2])/2-tw/2)+'px'; t.style.top=(fya(byy)-L.oy+(fb\[1]+fb\[3])/2+(mm.ca-mm.cd)/2-mm.asc)+'px';
  var hb=el('div','hit btn'); hb.style.left=(fxa(bxx)-L.ox)+'px'; hb.style.top=(fya(byy)-L.oy)+'px'; hb.style.width=sz(SH.btnW)+'px'; hb.style.height=sz(SH.btnH)+'px'; hb.setAttribute('data-h',labels\[i]\[1]); hb.setAttribute('data-close',(i===labels.length-1)?'1':''); grp.appendChild(hb);
  parts.btns.push({c:c,t:t,x:bxx,y:byy});
 }
 var rz=el('div','hit rsz'); rz.style.left=(fxa(x+w-SH.shadow-24)-L.ox)+'px'; rz.style.top=(fya(y+hh-24)-L.oy)+'px'; rz.style.width=sz(24)+'px'; rz.style.height=sz(24)+'px'; grp.appendChild(rz);
 return parts;
}
function renderBody(){
 var P=CUR; if(!P) return; var p=P.p, view=P.view, VL, i, n=VIS.length, sw=SH.scrollGap+SH.scrollW;
 clear(view);
 if(P.sb){ for(i=0;i<P.sb.length;i++) if(P.sb\[i].parentNode) P.sb\[i].parentNode.removeChild(P.sb\[i]); }
 var before=P.grp.childNodes.length;
 if(p.mode==='rows'){
  var rx=P.left+SH.rowsIn, rw=p.inner-SH.rowsIn-(p.scroll?sw:0);
  view.style.left=(fxa(rx)-P.L.ox-sz(60))+'px'; view.style.width=(sz(rw)+sz(60)+sz(24))+'px'; view.style.height=(sz(p.viewH)+sz(20))+'px'; view.style.top=(fya(P.top)-P.L.oy-sz(10))+'px';
  VL=new Layer(view,fxa(rx)-sz(60),fya(P.top)-sz(10));
  if(!n) VL.text(ROWS.length?'No matches':'Empty',rx+SH.rowTextX,P.top+30,24,'reg',SOFT);
  for(i=0;i<p.vis;i++){
   var idx=FIRST+i; if(idx>=n) break; var r=ROWS\[VIS\[idx]], on=(idx===SEL), ry=P.top+i*SH.rowPitch, name=txt(r.n), val=txt(r.v);
   VL.put(rowC(rw,on?'on':'idle'),rx,ry);
   VL.text(name,rx+SH.rowTextX,ry+30,24,'reg',on?WHITE:(r.g?SOFT:NAVY));
   var nw=width(name,'reg',24), room=rw-SH.rowTextX*2-nw-24, vrole=r.vh?'bold':'reg', vpx=fitPx(val,vrole,24,room,18);
   VL.text(val,rx,ry+30,vpx,vrole,on?WHITE:(r.vh?NAVY:SOFT),'right',rw-SH.rowTextX);
   var hb=el('div','hit srow'); hb.style.left=(fxa(rx)-VL.ox)+'px'; hb.style.top=(fya(ry)-VL.oy)+'px'; hb.style.width=sz(rw)+'px'; hb.style.height=sz(SH.rowH)+'px'; hb.setAttribute('data-r',String(idx)); view.appendChild(hb);
  }
  if(SEL>=FIRST&&SEL<FIRST+p.vis&&SEL<n){ var sy=P.top+(SEL-FIRST)*SH.rowPitch; VL.put(brkC(rw),rx-17,sy-17); VL.put(cvRaw('pointer'),rx-52,sy-29); }
  if(p.scroll) scrollbar(P.L,rx+rw+SH.scrollGap,P.top,p.viewH,FIRST/Math.max(1,n),p.vis/Math.max(1,n));
 }
 else {
  var tw=p.inner-((p.mode==='doc'||p.scroll)?sw:0);
  view.style.left=(fxa(P.left)-P.L.ox)+'px'; view.style.top=(fya(P.top)-P.L.oy)+'px'; view.style.width=(fxa(P.left+tw)-fxa(P.left))+'px'; view.style.height=(fya(P.top+p.viewH)-fya(P.top))+'px'; view.style.overflow='hidden';
  VL=new Layer(view,fxa(P.left),fya(P.top));
  if(p.mode==='table') tableBody(VL,P.left+SH.edge,P.top-FIRST,tw-SH.edge,O.cols||new Array());
  else docBody(VL,P.left,P.top-FIRST,tw,p.lines);
  if(p.scroll) scrollbar(P.L,P.left+tw+SH.scrollGap,P.top,p.viewH,FIRST/p.full,p.viewH/p.full);
 }
 P.sb=Array.prototype.slice.call(P.grp.childNodes,before);
}
function tableBody(L,x,y,w,cols){
 var ncell=Math.max(1,cols.length-1), right=x+w, colR=new Array(), i, j, first=true, yy=y, r, cy, rp=lo('secrule'), ink=secInk();
 for(i=0;i<ncell;i++) colR.push(right-(ncell-1-i)*SH.colW);
 for(j=0;j<VIS.length;j++){
  r=ROWS\[VIS\[j]];
  if(r.sec!==undefined){
   if(!first){ var mid=yy+fdiv(SH.secGap,2)-6, pw=Math.min(rp\[0],w); L.put(fitC('secrule',pw),x+fdiv(w-pw,2),Math.trunc(mid-(ink\[0]+ink\[1])/2+0.5)); yy+=SH.secGap; }
   cy=yy+fdiv(SH.pitch,2); L.text(tc(r.sec),x,cy,16,'bold',SOFT,'left',0,1);
   var cl=r.cl||new Array(); for(i=0;i<cl.length&&i<ncell;i++) L.text(tc(cl\[i]),colR\[i]-SH.colW,cy,16,'bold',SOFT,'right',SH.colW,1);
   yy+=SH.pitch;
  } else {
   cy=yy+fdiv(SH.pitch,2);
   var t=L.text(txt(r.t)+(r.tn?' '+txt(r.tn):''),x,cy,24,'reg',NAVY); if(r.h){ t.className+=' lk'; t.style.pointerEvents='auto'; t.setAttribute('data-h',txt(r.h)); }
   var cells=r.c||new Array();
   if(r.w){ if(cells.length) L.text(txt(cells\[0]),x,cy,24,'reg',NAVY,'right',w); }
   else for(i=0;i<cells.length&&i<ncell;i++){ var dim=(cols\[i+1]&&cols\[i+1].d); L.text(txt(cells\[i]),colR\[i]-SH.colW,cy,24,'reg',dim?SOFT:NAVY,'right',SH.colW); }
   yy+=SH.pitch;
  }
  first=false;
 }
}
var SECINK=null;
function secInk(){ if(SECINK) return SECINK; var im=raw('secrule'); if(!im){ SECINK=\[0,7]; return SECINK; } var c=cvRaw('secrule'), d=c.getContext('2d').getImageData(0,0,c.width,c.height).data, y0=-1, y1=-1, x, y; for(y=0;y<c.height;y++){ for(x=0;x<c.width;x++){ if(d\[(y*c.width+x)*4+3]>=100){ if(y0<0) y0=y; y1=y+1; break; } } } SECINK=\[Math.round(y0/G.ss),Math.round(y1/G.ss)]; if(G.set!=='1440') SECINK=\[y0,y1]; return SECINK; }
function docBody(L,x,y,w,lines){
 var yy=y, i, k, t, h, rl=lo('dbrule');
 for(i=0;i<lines.length;i++){
  k=lines\[i]\[0]; t=lines\[i]\[1]; h=lines\[i]\[2];
  if(k==='h1'){ L.put(fitC('dbrule',Math.min(rl\[0],w)),x-8,yy+h-rl\[1]+8); L.text(t,x+18,yy+fdiv(h,2)-4,38,'bold',NAVY); }
  else if(k==='h2') L.text(t,x+SH.edge,yy+fdiv(h,2),16,'bold',SOFT,'left',0,1);
  else if(k==='li'){ L.text(String.fromCharCode(8226),x+SH.edge-SH.bulletHang,yy+fdiv(h,2),24,'reg',SOFT); L.text(t,x+SH.edge,yy+fdiv(h,2),24,'reg',NAVY); }
  else if(k==='lc'||k==='p') L.text(t,x+SH.edge,yy+fdiv(h,2),24,'reg',NAVY);
  yy+=h;
 }
}
function applyFilter(){
 var q=FILT.toLowerCase(), i; VIS=new Array();
 for(i=0;i<ROWS.length;i++){ if(q===''||(ROWS\[i].sec===undefined&&LOWER\[i].indexOf(q)>=0)) VIS.push(i); }
 if(SEL>=VIS.length) SEL=VIS.length?0:-1;
}
function setSheet(pk){ var o=null; try{ o=JSON.parse(dec(pk)); }catch(e){ o=null; } if(!o) return; PEND=o; if(ARTOK) show(); }
function show(){
 var o=PEND; PEND=null; if(!o) return;
 var same=SHOWN&&txt(o.key)===KEY;
 setGeo(o.g||{});
 O=o; KEY=txt(o.key); SEQ=+o.seq||0; HOLD=!!o.hold; ONCLOSE=txt(o.onclose);
 O.mode=txt(o.mode)||'rows'; O.filt=(O.mode==='rows'&&!o.nofilter)?1:0;
 if(O.mode==='doc'){ O.blocks=docBlocks(DOCBUF); DOCBUF=''; if(O.blocks.length&&O.blocks\[0]\[0]==='h1'&&O.blocks\[0]\[1].split(' ').join('')===txt(O.title).split(' ').join('')) O.blocks=O.blocks.slice(1); ROWS=new Array(); }
 else { ROWS=PENDROWS||new Array(); }
 PENDROWS=null;
 LOWER=new Array(); var i; for(i=0;i<ROWS.length;i++){ var r=ROWS\[i]; LOWER.push((txt(r.n)+' '+txt(r.v)+' '+txt(r.t)+' '+txt(r.tn)+' '+(r.c?r.c.join(' '):'')).toLowerCase()); }
 if(!same){ FIRST=0; SEL=(O.mode==='rows'&&ROWS.length)?0:-1; FILT=''; PAN={x:0,y:0}; SIZE=null; var szs=parseSizes(o.sizes), k=txt(o.kind); if(szs\[k]) SIZE={w:Math.max(620,Math.min(1100,szs\[k].w)),h:Math.max(300,Math.min(1200,szs\[k].h))}; }
 applyFilter();
 var old=CUR, stage=document.getElementById('stage');
 CUR=build(); stage.appendChild(CUR.grp); renderBody(); KEYSON=true; keysUnder();
 if(old&&old.grp.parentNode){ if(same){ animateEl(CUR.view,\[{opacity:0.4},{opacity:1}],100,EASE.lin,0); } old.grp.parentNode.removeChild(old.grp); }
 placeCtl();
 if(!same){ animateEl(CUR.grp,\[{opacity:0,transform:'translateY('+sz(12)+'px)'},{opacity:1,transform:'translateY(0px)'}],160,EASE.cubicOut,0); }
 SHOWN=true;
 if(!HOLD) wsc(CTL,same?{'is-visible':'true'}:{'is-visible':'true','focus':'true'});
 if(CUR.filter&&!same){ try{ CUR.filter.focus(); }catch(e){} }
 topic({sheetpage:'shown',seq:SEQ});
}
function parseSizes(s){ var o={}, a=String(s||'').split('&'), i, p, d; for(i=0;i<a.length;i++){ p=a\[i].split('='); if(p.length===2){ d=dec(p\[1]).split('x'); if(d.length===2) o\[dec(p\[0])]={w:+d\[0],h:+d\[1]}; } } return o; }
var MARGIN=24;
var KEYSEL=null, KEYSON=true;
function artCols(n){ var c=cvRaw(n), d=c.getContext('2d').getImageData(0,0,c.width,c.height).data, x0=-1, x1=-1, x, y; for(x=0;x<c.width;x++){ for(y=0;y<c.height;y++){ if(d\[(y*c.width+x)*4+3]>=100){ if(x0<0) x0=x; x1=x+1; break; } } } return \[x0,x1]; }
function guidePlace(sdx,first,guide){
 var sc=G.ss, gx=pyround(first-76-width(guide,'reg',24)), lsb=inkf(guide,'reg',24)\[0], kg=Math.round(9*sc), c1=artCols('gmark')\[1];
 var mx=pyround(((gx+sdx)*sc+lsb-kg-c1)/sc-sdx), lf=(sc===1)?(mx+sdx):Math.round((mx+sdx)*sc);
 return \[mx,(lf+c1+kg-lsb)/sc-sdx];
}
function keysUnder(){
 if(KEYSEL&&KEYSEL.parentNode) KEYSEL.parentNode.removeChild(KEYSEL); KEYSEL=null;
 if(!CUR||!KEYSON||G.menu) return;
 var P=CUR, pairs=(P.p.mode==='rows')?\[\['Esc','Close']]:\[\['Up+Down','Scroll'],\['Esc','Close']], guide=(P.p.mode==='rows')?txt(O.hint):'';
 var vw=P.w-SH.shadow, vh=P.h, cx=P.x+G.dx+vw/2, cy=P.y+G.dy+vh+14+18, probe=hintDraws(null,0,pairs,INK), left=probe.first;
 if(guide){ left=guidePlace(0,probe.first,guide)\[0]; }
 var sdx=pyround(cx+(HF.right-left)/2-HF.right), sdy=pyround(cy-HF.cy), host=el('div','a grp keys'), L=new Layer(host,0,0), r=drawHints(L,sdx,sdy,pairs,INK);
 if(guide){ var gp=guidePlace(sdx,r.first,guide), ox=G.dx, oy=G.dy; G.dx=sdx; G.dy=sdy; var mk=lo('gmark'); L.put(cvRaw('gmark'),gp\[0],HF.cy-fdiv(mk\[1],2)); L.text(guide,gp\[1],HF.cy,24,'reg',PALE); G.dx=ox; G.dy=oy; }
 document.getElementById('stage').appendChild(host); KEYSEL=host;
}
function keysOff(){ KEYSON=false; keysUnder(); placeCtl(); }
function keysOn(){ KEYSON=true; keysUnder(); placeCtl(); }
function placeCtl(){
 var P=CUR, x0=fxa(P.x)-MARGIN, y0=fya(P.y)-MARGIN, x1=fxa(P.x+P.w)+MARGIN, y1=fya(P.y+P.h)+MARGIN, t=G.t||1;
 if(KEYSEL){ var kr=keysRect(KEYSEL); x0=Math.min(x0,kr\[0]-MARGIN); x1=Math.max(x1,kr\[2]+MARGIN); y1=Math.max(y1,kr\[3]+MARGIN); }
 var px=Math.round(G.px0+x0*t), py=Math.round(G.py0+y0*t);
 root.style.transform=(t===1)?('translate('+(-x0)+'px,'+(-y0)+'px)'):('translate('+(G.px0-px)+'px,'+(G.py0-py)+'px) scale('+t+')');
 P.ctl={x:px,y:py,w:Math.round(G.px0+x1*t)-px,h:Math.round(G.py0+y1*t)-py};
 wsc(CTL,{pos:(px+PAN.x)+','+(py+PAN.y),size:P.ctl.w+'x'+P.ctl.h});
}
function keysRect(e){ var k=e.querySelectorAll('canvas,.t'), i, r=\[1e9,1e9,-1e9,-1e9], a, b; for(i=0;i<k.length;i++){ a=parseFloat(k\[i].style.left)||0; b=parseFloat(k\[i].style.top)||0; r\[0]=Math.min(r\[0],a); r\[1]=Math.min(r\[1],b); r\[2]=Math.max(r\[2],a+(k\[i].offsetWidth||k\[i].width||0)); r\[3]=Math.max(r\[3],b+(k\[i].offsetHeight||k\[i].height||0)); } return r; }
function hideSheet(){ SHOWN=false; }
function closeSheet(){ if(!SHOWN) return; SHOWN=false; if(ONCLOSE){ var oc=hrefParams(ONCLOSE); if(oc&&window.BYOND) BYOND.topic(oc); } if(CUR) animateEl(CUR.grp,\[{opacity:1},{opacity:0}],100,EASE.quadIn,0); setTimeout(function(){ topic({sheetpage:'close'}); },100); }
function hrefParams(h){ var q=h.indexOf('?'); if(q<0) return null; var o={}, s=h.substring(q+1).split('&').join(';').split(';'), i, k; for(i=0;i<s.length;i++){ if(!s\[i]) continue; k=s\[i].indexOf('='); if(k<0) o\[dec(s\[i])]=''; else o\[dec(s\[i].substring(0,k))]=dec(s\[i].substring(k+1)); } return o; }
function link(h){ h=txt(h); if(!h) return; var hl=h.toLowerCase(); if(hl.indexOf('http://')===0||hl.indexOf('https://')===0){ topic({sheetpage:'link',url:h}); return; } var p=hrefParams(h); if(p&&window.BYOND) BYOND.topic(p); }
function scrollBy(d){ var P=CUR; if(!P) return; var p=P.p; if(p.mode==='rows'){ FIRST=Math.max(0,Math.min(Math.max(0,VIS.length-p.vis),FIRST+d)); } else { var step=(p.mode==='doc')?SH.docPitch:SH.pitch; FIRST=Math.max(0,Math.min(Math.max(0,p.full-p.viewH),FIRST+d*step)); } renderBody(); }
document.addEventListener('wheel',function(e){ scrollBy((e.deltaY>0)?1:-1); e.preventDefault(); },{passive:false});
document.addEventListener('input',function(e){ if(CUR&&e.target===CUR.filter){ FILT=CUR.filter.value; FIRST=0; applyFilter(); SEL=VIS.length?0:-1; renderBody(); } });
document.addEventListener('keydown',function(e){
 var k=e.key;
 if(k==='Escape'){ closeSheet(); e.preventDefault(); return; }
 if(!CUR) return;
 if(CUR.p.mode==='rows'){
  if(k==='ArrowDown'||k==='ArrowUp'){ var n=VIS.length; if(!n) return; SEL=Math.max(0,Math.min(n-1,SEL+((k==='ArrowDown')?1:-1))); if(SEL<FIRST) FIRST=SEL; if(SEL>=FIRST+CUR.p.vis) FIRST=SEL-CUR.p.vis+1; renderBody(); e.preventDefault(); return; }
  if(k==='Enter'&&SEL>=0&&SEL<VIS.length){ var r=ROWS\[VIS\[SEL]]; link(r.nh||r.vh); e.preventDefault(); return; }
 } else if(k==='ArrowDown'||k==='ArrowUp'){ scrollBy((k==='ArrowDown')?1:-1); e.preventDefault(); }
});
document.addEventListener('click',function(e){
 var t=e.target;
 if(t.classList.contains('btn')){ if(t.getAttribute('data-close')==='1') closeSheet(); else link(t.getAttribute('data-h')); return; }
 if(t.classList.contains('srow')){ var idx=+t.getAttribute('data-r'), r=ROWS\[VIS\[idx]]; SEL=idx; renderBody(); var fx=e.offsetX, half=t.offsetWidth/2; if(r.vh&&fx>half) link(r.vh); else if(r.nh) link(r.nh); else if(r.vh) link(r.vh); return; }
 if(t.classList.contains('lk')){ link(t.getAttribute('data-h')); return; }
});
document.addEventListener('pointerdown',function(e){
 if(e.button!==0) return; var t=e.target;
 if(t.classList.contains('bar')){ DRAG={sx:e.screenX,sy:e.screenY,x:PAN.x,y:PAN.y}; try{ t.setPointerCapture(e.pointerId); }catch(err){} animateEl(t,\[{filter:'brightness(1.15)'},{filter:'brightness(1.08)'}],120,EASE.cubicOut,0); e.preventDefault(); return; }
 if(t.classList.contains('rsz')){ RSZ={sx:e.screenX,sy:e.screenY,w:CUR.w,h:CUR.h}; try{ t.setPointerCapture(e.pointerId); }catch(err){} e.preventDefault(); }
});
document.addEventListener('pointermove',function(e){
 if(DRAG){ PAN.x=DRAG.x+(e.screenX-DRAG.sx); PAN.y=DRAG.y+(e.screenY-DRAG.sy); if(!PANQ){ PANQ=true; requestAnimationFrame(flushPan); } }
 else if(RSZ){ SIZE={w:Math.max(620,Math.min(1100,Math.round(RSZ.w+(e.screenX-RSZ.sx)/G.ss))),h:Math.max(300,Math.min(1200,Math.round(RSZ.h+(e.screenY-RSZ.sy)/G.ss)))}; if(!RSQ){ RSQ=true; requestAnimationFrame(flushSize); } }
});
document.addEventListener('pointerup',function(e){ if(DRAG){ DRAG=null; flushPan(); } if(RSZ){ RSZ=null; flushSize(); topic({sheetpage:'size',k:txt(O.kind),sw:SIZE.w,sh:SIZE.h}); } });
var PANQ=false, RSQ=false;
function flushPan(){ PANQ=false; if(!CUR||!CUR.ctl) return; wsc(CTL,{pos:(CUR.ctl.x+PAN.x)+','+(CUR.ctl.y+PAN.y)}); }
function flushSize(){ RSQ=false; if(!CUR) return; var old=CUR, stage=document.getElementById('stage'); CUR=build(); stage.appendChild(CUR.grp); renderBody(); keysUnder(); if(old.grp.parentNode) old.grp.parentNode.removeChild(old.grp); placeCtl(); }
document.addEventListener('contextmenu',function(e){ e.preventDefault(); });
ARTCB=function(){ if(PEND) show(); };
function boot(){ topic({sheetpage:'ready'}); }
if(window.BYOND){ boot(); } else { window.addEventListener('byond-ready',boot); }

</script></body></html>
"}
