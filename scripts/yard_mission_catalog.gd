extends RefCounted
## Mission order, actions, and voice lines from the original Roku backyard.

const MISSIONS := {
	&"pops": [
		{"title": "Pops' Happy Visit", "steps": [
			{"area": &"yard", "action": &"stitch", "hint": "Give Stitch a loving pet for Pops!", "audio": preload("res://assets/mission-narration/45689477895e655c.mp3")},
			{"area": &"house", "action": &"twirl", "hint": "Come inside and show Pops a twirl! Press {twirl}.", "audio": null},
		]},
		{"title": "Pops' Garden Helpers", "steps": [
			{"area": &"garden", "action": &"water", "hint": "Water the garden flowers for Pops!", "audio": preload("res://assets/mission-narration/91a054c17293f9ff.mp3")},
			{"area": &"garden", "action": &"pick", "hint": "Pick fresh vegetables to tell Pops about!", "audio": preload("res://assets/mission-narration/83053fb1be4d9977.mp3")},
		]},
		{"title": "Pops' Birdsong Morning", "steps": [
			{"area": &"grove", "action": &"birdbath", "hint": "Give the garden birds fresh water for Pops!", "audio": preload("res://assets/mission-narration/708e42823c6111d8.mp3")},
			{"area": &"grove", "action": &"dig", "hint": "Fill the yellow bucket with the shovel!", "audio": preload("res://assets/mission-narration/03ffa91b0c8a6049.mp3")},
		]},
		{"title": "Pops' Family Picnic", "steps": [
			{"area": &"deck", "action": &"deckflowers", "hint": "Water the deck flowers for our family picnic!", "audio": preload("res://assets/mission-narration/4d7a21704ea813f6.mp3")},
			{"area": &"deck", "action": &"settable", "hint": "Set the patio table for Pops' picnic!", "audio": preload("res://assets/mission-narration/dde194a0431f60b7.mp3")},
		]},
		{"title": "Pops' Bouncy Story", "steps": [
			{"area": &"yard", "action": &"hippityhop", "hint": "Ride the hippity hop to make Pops smile!", "audio": preload("res://assets/mission-narration/bdf2180df6c3237a.mp3")},
			{"area": &"yard", "action": &"bubbles", "hint": "Blow big bubbles for Pops' backyard story!", "audio": preload("res://assets/mission-narration/75bab6009bcf0362.mp3")},
		]},
		{"title": "Pops' Space Adventure", "steps": [
			{"area": &"mars", "action": &"redrock", "hint": "Use the Space Crate and collect 10 Mars rocks for Pops!", "audio": preload("res://assets/mission-narration/fa106050842f212e.mp3")},
			{"area": &"house", "action": &"twirl", "hint": "Come back inside and celebrate with Pops! Press {twirl}.", "audio": null},
		]},
	],
	&"daddy": [
		{"title": "Swing Mission", "steps": [
			{"area": &"playset", "action": &"swing", "hint": "Go to the playset and swing high!", "audio": preload("res://assets/mission-narration/d007ab15c14b1717.mp3")},
		]},
		{"title": "Rainbow Mission", "steps": [
			{"area": &"garden", "action": &"water", "hint": "Water the flowers to make a rainbow!", "audio": preload("res://assets/mission-narration/8bb9e5b1c601570d.mp3")},
		]},
		{"title": "Campfire Helper Mission", "steps": [
			{"area": &"firepit", "action": &"sticks", "hint": "Gather sticks by the firepit!", "audio": preload("res://assets/mission-narration/c446ed7041cd2d21.mp3")},
		]},
		{"title": "Puppy Pal Mission", "steps": [
			{"area": &"yard", "action": &"stitch", "hint": "Find Stitch in the yard and pet her!", "audio": preload("res://assets/mission-narration/9b3a9ece9afbb74b.mp3")},
		]},
		{"title": "Flower Power Mission", "steps": [
			{"area": &"garden", "action": &"water", "hint": "Give the garden flowers a big drink!", "audio": preload("res://assets/mission-narration/7297c6a44dee9f33.mp3")},
		]},
		{"title": "Veggie Victory", "steps": [
			{"area": &"garden", "action": &"pick", "hint": "Pick the vegetables in the garden!", "audio": preload("res://assets/mission-narration/ebca409db98b8294.mp3")},
		]},
		{"title": "Ladybug Detective", "steps": [
			{"area": &"garden", "action": &"ladybug", "hint": "Find the hidden ladybug!", "audio": preload("res://assets/mission-narration/c13c757d2ea32b55.mp3")},
		]},
		{"title": "Slide Superstar", "steps": [
			{"area": &"playset", "action": &"slide", "hint": "Climb up and zoom down the slide!", "audio": preload("res://assets/mission-narration/ee904353f83f9cd7.mp3")},
		]},
		{"title": "Secret Clubhouse Mission", "steps": [
			{"area": &"playset", "action": &"clubhouse", "hint": "Explore the secret clubhouse!", "audio": preload("res://assets/mission-narration/eac1fc14e32ba027.mp3")},
		]},
		{"title": "S'more Sparkle", "steps": [
			{"area": &"firepit", "action": &"smore", "hint": "Make a yummy s'more at the firepit!", "audio": preload("res://assets/mission-narration/c717c134ca746007.mp3")},
		]},
		{"title": "Garden Helper Quest", "steps": [
			{"area": &"garden", "action": &"water", "hint": "First, water the flowers!", "audio": preload("res://assets/mission-narration/caa455f7818d1455.mp3")},
			{"area": &"garden", "action": &"pick", "hint": "Now pick the vegetables!", "audio": preload("res://assets/mission-narration/6c0e33f5fc4df879.mp3")},
		]},
		{"title": "Playset Parade", "steps": [
			{"area": &"playset", "action": &"slide", "hint": "Start with the slide!", "audio": preload("res://assets/mission-narration/aab7527af29dee18.mp3")},
			{"area": &"playset", "action": &"swing", "hint": "Next, swing high!", "audio": preload("res://assets/mission-narration/6f5f8a0c51b2fc94.mp3")},
			{"area": &"playset", "action": &"clubhouse", "hint": "Finish in the secret clubhouse!", "audio": preload("res://assets/mission-narration/46601266a1dab20e.mp3")},
		]},
		{"title": "Campfire Crew", "steps": [
			{"area": &"firepit", "action": &"sticks", "hint": "Gather sticks for the fire!", "audio": preload("res://assets/mission-narration/572499721000f7f7.mp3")},
			{"area": &"firepit", "action": &"smore", "hint": "Celebrate by making a s'more!", "audio": preload("res://assets/mission-narration/9ac9ffb405b8a3fe.mp3")},
		]},
		{"title": "Backyard Best Friends", "steps": [
			{"area": &"yard", "action": &"stitch", "hint": "Give Stitch a friendly pet!", "audio": preload("res://assets/mission-narration/d74c21dd6b97d799.mp3")},
			{"area": &"playset", "action": &"swing", "hint": "Then go swing at the playset!", "audio": preload("res://assets/mission-narration/2124e2b444e00b62.mp3")},
		]},
		{"title": "Rainbow Picnic Adventure", "steps": [
			{"area": &"garden", "action": &"water", "hint": "Water the colorful flowers!", "audio": preload("res://assets/mission-narration/ec3d5e08a772e6e8.mp3")},
			{"area": &"garden", "action": &"pick", "hint": "Pick vegetables for the picnic!", "audio": preload("res://assets/mission-narration/61151d3994e224d4.mp3")},
			{"area": &"firepit", "action": &"smore", "hint": "Make a s'more for dessert!", "audio": preload("res://assets/mission-narration/a0c92eda1b3dfa8f.mp3")},
		]},
		{"title": "Tiny Explorer Quest", "steps": [
			{"area": &"garden", "action": &"ladybug", "hint": "Find the tiny ladybug!", "audio": preload("res://assets/mission-narration/93768c72bc2da7a2.mp3")},
			{"area": &"playset", "action": &"clubhouse", "hint": "Explore the secret clubhouse!", "audio": preload("res://assets/mission-narration/f62ed8cd26acf70d.mp3")},
		]},
		{"title": "Three-Place Challenge", "steps": [
			{"area": &"garden", "action": &"water", "hint": "Help at the garden first!", "audio": preload("res://assets/mission-narration/62413ff4c2056c60.mp3")},
			{"area": &"playset", "action": &"swing", "hint": "Swing high at the playset!", "audio": preload("res://assets/mission-narration/388eb5ba3c146eac.mp3")},
			{"area": &"firepit", "action": &"sticks", "hint": "Finish by gathering sticks!", "audio": preload("res://assets/mission-narration/1c7e5c71a50aa1b0.mp3")},
		]},
		{"title": "Genevieve's Grand Adventure", "steps": [
			{"area": &"yard", "action": &"stitch", "hint": "Begin by petting Stitch!", "audio": preload("res://assets/mission-narration/94a40b4ea874eec1.mp3")},
			{"area": &"garden", "action": &"water", "hint": "Water the flowers!", "audio": preload("res://assets/mission-narration/8ca0ef2a0613d267.mp3")},
			{"area": &"garden", "action": &"pick", "hint": "Pick the vegetables!", "audio": preload("res://assets/mission-narration/c69b762609135935.mp3")},
			{"area": &"playset", "action": &"slide", "hint": "Zoom down the slide!", "audio": preload("res://assets/mission-narration/e7ef0b7630fa8799.mp3")},
			{"area": &"playset", "action": &"swing", "hint": "Swing as high as you can!", "audio": preload("res://assets/mission-narration/54373f5f8fd41bb4.mp3")},
			{"area": &"playset", "action": &"clubhouse", "hint": "Explore the clubhouse!", "audio": preload("res://assets/mission-narration/933981832157e592.mp3")},
			{"area": &"firepit", "action": &"sticks", "hint": "Gather sticks at the firepit!", "audio": preload("res://assets/mission-narration/c114825c7ceb59fb.mp3")},
			{"area": &"firepit", "action": &"smore", "hint": "Finish with a yummy s'more!", "audio": preload("res://assets/mission-narration/9b25be523e38cf76.mp3")},
		]},
		{"title": "Red Planet Rock Hunt", "steps": [
			{"area": &"mars", "action": &"redrock", "hint": "Fly to Mars. Walk over all 10 glowing rocks!", "audio": preload("res://assets/mission-narration/0288d7ba78d661e2.mp3")},
		]},
		{"title": "Saturn Ring Mission", "steps": [
			{"area": &"saturn", "action": &"rings", "hint": "Fly to Saturn. Collect 10 sparkling rings!", "audio": preload("res://assets/mission-narration/3e3bca3609f403e2.mp3")},
		]},
		{"title": "Neptune Crystal Quest", "steps": [
			{"area": &"neptune", "action": &"bluecrystal", "hint": "Fly to Neptune. Collect 10 blue crystals!", "audio": preload("res://assets/mission-narration/92ad38d94f267d02.mp3")},
		]},
		{"title": "Planet Hopper Mission", "steps": [
			{"area": &"mars", "action": &"redrock", "hint": "First, collect 10 glowing rocks on Mars!", "audio": preload("res://assets/mission-narration/41bda9ea6aceda06.mp3")},
			{"area": &"saturn", "action": &"rings", "hint": "Next, collect 10 sparkling rings on Saturn!", "audio": preload("res://assets/mission-narration/57d2ed1c7a98d4f8.mp3")},
			{"area": &"neptune", "action": &"bluecrystal", "hint": "Finish with 10 blue crystals on Neptune!", "audio": preload("res://assets/mission-narration/7b42ae4f3060cc9c.mp3")},
		]},
		{"title": "Bird Bath Helper", "steps": [
			{"area": &"grove", "action": &"birdbath", "hint": "Visit Birdsong Garden and fill the bird bath!", "audio": preload("res://assets/mission-narration/bb2f9bbcd28d5b73.mp3")},
		]},
		{"title": "Tree Hanger Mission", "steps": [
			{"area": &"grove", "action": &"treehang", "hint": "Find the big tree in Birdsong Garden and hang from it!", "audio": preload("res://assets/mission-narration/29fe4adff5932dc5.mp3")},
		]},
		{"title": "Bushy Treasure Hunt", "steps": [
			{"area": &"grove", "action": &"bushes", "hint": "Explore the bushes in Birdsong Garden!", "audio": preload("res://assets/mission-narration/e2b98a516e70c1b1.mp3")},
		]},
		{"title": "Birdsong Garden Adventure", "steps": [
			{"area": &"grove", "action": &"treehang", "hint": "First, hang from the big tree!", "audio": preload("res://assets/mission-narration/f57391d452998f46.mp3")},
			{"area": &"grove", "action": &"bushes", "hint": "Next, explore the bushes!", "audio": preload("res://assets/mission-narration/4b8fd6468ae01e80.mp3")},
			{"area": &"grove", "action": &"birdbath", "hint": "Fill the bird bath!", "audio": preload("res://assets/mission-narration/bc950c8f6ce0d1ab.mp3")},
			{"area": &"grove", "action": &"weed", "hint": "Finish by pulling the weeds!", "audio": preload("res://assets/mission-narration/b4f313cb765d0ec6.mp3")},
		]},
		{"title": "Deck Flower Helper", "steps": [
			{"area": &"deck", "action": &"deckflowers", "hint": "Go onto the deck and water the flowers!", "audio": preload("res://assets/mission-narration/a1b8afe7e7aa5d23.mp3")},
		]},
		{"title": "Patio Table Mission", "steps": [
			{"area": &"deck", "action": &"settable", "hint": "Go onto the deck and set the patio table!", "audio": preload("res://assets/mission-narration/3e8768bdc7901ed5.mp3")},
		]},
		{"title": "Wind Chime Song", "steps": [
			{"area": &"deck", "action": &"windchimes", "hint": "Ring the wind chimes on the deck!", "audio": preload("res://assets/mission-narration/85e859f8d34681e5.mp3")},
		]},
		{"title": "Deck Party Mission", "steps": [
			{"area": &"deck", "action": &"deckflowers", "hint": "First, water the deck flowers!", "audio": preload("res://assets/mission-narration/532aa60855676abd.mp3")},
			{"area": &"deck", "action": &"settable", "hint": "Next, set the patio table!", "audio": preload("res://assets/mission-narration/a7bed44f8bf3e607.mp3")},
			{"area": &"deck", "action": &"windchimes", "hint": "Finish by ringing the wind chimes!", "audio": preload("res://assets/mission-narration/33c1a69600eb4de2.mp3")},
		]},
		{"title": "Garden Weed Helper", "steps": [
			{"area": &"grove", "action": &"weed", "hint": "Pull the weeds in Birdsong Garden!", "audio": preload("res://assets/mission-narration/4b3cd038b5816f9f.mp3")},
		]},
		{"title": "Birdsong Garden Helpers", "steps": [
			{"area": &"grove", "action": &"weed", "hint": "First, pull the garden weeds!", "audio": preload("res://assets/mission-narration/65be491e9f874258.mp3")},
			{"area": &"grove", "action": &"birdbath", "hint": "Then give the birds fresh water!", "audio": preload("res://assets/mission-narration/37adf7e651ac6a91.mp3")},
		]},
		{"title": "Twirling Star", "steps": [
			{"area": &"yard", "action": &"twirl", "hint": "Twirl in the yard with {twirl}.", "audio": null},
		]},
		{"title": "Dance and Play", "steps": [
			{"area": &"yard", "action": &"twirl", "hint": "Twirl in the yard with {twirl}.", "audio": null},
			{"area": &"playset", "action": &"swing", "hint": "Next, have a ride on the swing!", "audio": preload("res://assets/mission-narration/3e6f664c2ef70fd7.mp3")},
		]},
		{"title": "Friendly Cow Cuddles", "steps": [
			{"area": &"yard", "action": &"cow", "hint": "Pet a cow peeking through the left trees!", "audio": preload("res://assets/mission-narration/b98960176ca053bb.mp3")},
		]},
	],
	&"mommy": [
		{"title": "Mommy's Flower Helpers", "steps": [
			{"area": &"garden", "action": &"water", "hint": "Water the garden flowers for Mommy!", "audio": preload("res://assets/mission-narration/8ba85e7f629bec38.mp3")},
		]},
		{"title": "Mommy's Puppy Cuddles", "steps": [
			{"area": &"yard", "action": &"stitch", "hint": "Find Stitch and give her a loving pet!", "audio": preload("res://assets/mission-narration/9ff3f76e3c72e65f.mp3")},
		]},
		{"title": "Mommy's Patio Picnic", "steps": [
			{"area": &"deck", "action": &"settable", "hint": "Set the patio table for our picnic!", "audio": preload("res://assets/mission-narration/2056b1e06e8ac324.mp3")},
		]},
		{"title": "Mommy's Bird Helpers", "steps": [
			{"area": &"grove", "action": &"birdbath", "hint": "Fill the bird bath for our garden birds!", "audio": preload("res://assets/mission-narration/179fb2e65d413b35.mp3")},
		]},
		{"title": "Mommy's Garden Basket", "steps": [
			{"area": &"garden", "action": &"pick", "hint": "Pick fresh vegetables for Mommy!", "audio": preload("res://assets/mission-narration/7234f1515523497f.mp3")},
		]},
		{"title": "Mommy's Deck Garden", "steps": [
			{"area": &"deck", "action": &"deckflowers", "hint": "Give the deck flowers a nice drink!", "audio": preload("res://assets/mission-narration/2736ef94849e370a.mp3")},
		]},
		{"title": "Mommy's Weed Helpers", "steps": [
			{"area": &"grove", "action": &"weed", "hint": "Pull weeds to help our garden grow!", "audio": preload("res://assets/mission-narration/1148331bea2683e6.mp3")},
		]},
		{"title": "Mommy's Twirling Star", "steps": [
			{"area": &"yard", "action": &"twirl", "hint": "Twirl in the yard with {twirl}.", "audio": null},
		]},
		{"title": "Mommy's Cow Friends", "steps": [
			{"area": &"yard", "action": &"cow", "hint": "Pet a cow by the left trees for Mommy!", "audio": preload("res://assets/mission-narration/eaad1ec5d4d1301a.mp3")},
		]},
	],
	&"pappy": [
		{"title": "Pappy's Campfire Helpers", "steps": [
			{"area": &"firepit", "action": &"sticks", "hint": "Gather sticks by the firepit for Pappy!", "audio": preload("res://assets/mission-narration/f7d2c2a928407744.mp3")},
			{"area": &"firepit", "action": &"smore", "hint": "Make a yummy s'more with Grandpa!", "audio": preload("res://assets/mission-narration/d611f7a95e8db0f3.mp3")},
		]},
		{"title": "Pappy's Birdsong Visit", "steps": [
			{"area": &"grove", "action": &"birdbath", "hint": "Fill the bird bath in Birdsong Garden!", "audio": preload("res://assets/mission-narration/22ee6669693e7836.mp3")},
			{"area": &"grove", "action": &"dig", "hint": "Use the shovel to fill the yellow bucket!", "audio": preload("res://assets/mission-narration/ea7a455b2b3ebddd.mp3")},
		]},
		{"title": "Pappy's Puppy Playtime", "steps": [
			{"area": &"yard", "action": &"stitch", "hint": "Give Stitch a loving pet for Pappy!", "audio": preload("res://assets/mission-narration/41d29a669e73a836.mp3")},
			{"area": &"yard", "action": &"bubbles", "hint": "Blow big bubbles to show Grandpa!", "audio": preload("res://assets/mission-narration/dbaf2d41285f9f0c.mp3")},
		]},
		{"title": "Pappy's Picnic Surprise", "steps": [
			{"area": &"garden", "action": &"pick", "hint": "Pick fresh vegetables in the food garden!", "audio": preload("res://assets/mission-narration/dd1e9cf2326db0b6.mp3")},
			{"area": &"deck", "action": &"settable", "hint": "Set the patio table for Pappy's picnic!", "audio": preload("res://assets/mission-narration/aaf916ead52ec26e.mp3")},
		]},
		{"title": "Pappy's Bouncy Adventure", "steps": [
			{"area": &"yard", "action": &"hippityhop", "hint": "Take a hippity hop ride around the yard!", "audio": preload("res://assets/mission-narration/3a82cd0da1115864.mp3")},
			{"area": &"playset", "action": &"swing", "hint": "Visit the playset and swing high!", "audio": preload("res://assets/mission-narration/7d9f43eefb967a30.mp3")},
		]},
		{"title": "Pappy's Star Explorer", "steps": [
			{"area": &"mars", "action": &"redrock", "hint": "Use the Space Crate and collect 10 glowing Mars rocks!", "audio": preload("res://assets/mission-narration/4c6166afc5812567.mp3")},
			{"area": &"firepit", "action": &"fireswing1", "hint": "Come back to the firepit and rock on the bench!", "audio": preload("res://assets/mission-narration/b28696ab19e29550.mp3")},
		]},
	],
	&"gigi": [
		{"title": "Gigi's Deck Flowers", "steps": [
			{"area": &"deck", "action": &"deckflowers", "hint": "Give Gigi's deck flowers a nice drink!", "audio": preload("res://assets/mission-narration/f7e52230fa534d32.mp3")},
			{"area": &"deck", "action": &"windchimes", "hint": "Ring the wind chimes for Grandma!", "audio": preload("res://assets/mission-narration/e572c3540733555e.mp3")},
		]},
		{"title": "Gigi's Garden Picnic", "steps": [
			{"area": &"garden", "action": &"pick", "hint": "Pick fresh vegetables for Gigi's picnic!", "audio": preload("res://assets/mission-narration/3efa1c7242d18c31.mp3")},
			{"area": &"deck", "action": &"settable", "hint": "Come back to the deck and set the patio table!", "audio": preload("res://assets/mission-narration/4e3e0b6d65b4e052.mp3")},
		]},
		{"title": "Gigi's Little Garden Helpers", "steps": [
			{"area": &"grove", "action": &"birdbath", "hint": "Fill the bird bath for Gigi's bird friends!", "audio": preload("res://assets/mission-narration/26c8d3ca19e75e29.mp3")},
			{"area": &"garden", "action": &"water", "hint": "Water the garden flowers for Grandma!", "audio": preload("res://assets/mission-narration/d595c8fbf481eae7.mp3")},
		]},
		{"title": "Gigi's Playtime Surprise", "steps": [
			{"area": &"yard", "action": &"bubbles", "hint": "Blow big bubbles to show Gigi!", "audio": preload("res://assets/mission-narration/1f01893c015652a2.mp3")},
			{"area": &"deck", "action": &"twirl", "hint": "Come back to Gigi and twirl on the deck with {twirl}.", "audio": null},
		]},
	],
}

const COMPLETE := {
	&"pops": preload("res://assets/mission-narration/f79e2a969f4d3af6.mp3"),
	&"daddy": preload("res://assets/mission-narration/869cf6a91d69024a.mp3"),
	&"mommy": preload("res://assets/mission-narration/6a5c1de4227d2236.mp3"),
	&"pappy": preload("res://assets/mission-narration/b72eb57da16eb7cf.mp3"),
	&"gigi": preload("res://assets/mission-narration/a40d356b3e926a94.mp3"),
}
