//
//  SPEGameEngine.h
//  Spedition
//
//  Created by Hanzzo on 22.2.2014.
//  Copyright (c) 2014 Caputxa. All rights reserved.
//

#import <Foundation/Foundation.h>
#import "SPEPlayer.h"
#import "SPENode.h"
#import "SPEContractCard.h"

@interface SPEGameEngine : NSObject <NSCoding>

typedef NS_ENUM(NSInteger, MapType)
{
    europe,
    unitedstates,
    japan
};

typedef NS_ENUM(NSInteger, CurrencyCode)
{
    NONE,
    EUR,
    USD,
    JPY
};

@property (nonatomic) BOOL useAuction;
@property (nonatomic) NSInteger contractExpiring;
@property (nonatomic) MapType mapType;
@property (nonatomic) SPEPlayer *playerOnTurn;          //player currently on turn
@property (nonatomic) SPEPlayer *playerOnAuctionTurn;   //player currently bidding
@property (nonatomic) BOOL playerMoved;                 //whether it is post-movement phase
@property (nonatomic) NSArray *customers;               //list of customers that issue contracts
@property (nonatomic) NSArray *players;                 //list of players
@property (nonatomic) NSMutableArray *offeredContracts; //list of currently offered contracts
@property (nonatomic) NSDictionary *nodes;
@property (nonatomic) NSMutableArray *plannedRoute;
@property (nonatomic) NSMutableArray *actualRoute;
@property (nonatomic) NSArray *rolledDice;
@property (nonatomic) BOOL usedBonusDice;
@property (nonatomic) NSUInteger cardLimit;
@property (nonatomic) NSUInteger cardsUsed;
@property (nonatomic) SPENode* closedRoad;
@property (nonatomic) NSString* roadJustClosedNear;
@property (nonatomic) BOOL roadsAreClickable;


//init
- (id)init;
- (id)initWithPlayers:(NSArray*)players
        withCustomers:(NSArray*)customers
          withMapType:(MapType)type
        withCardLimit:(NSUInteger)cardLimit
          withAuction:(BOOL)useAuction
         withExpiring:(NSInteger)useExpiring;

//get new contract
- (SPEContract *)newRandomContract;

//buy truck, acquire, load, unload actions
- (BOOL)canReplaceTruck;
- (void)replaceTruckWithNewTruck;
- (NSInteger)getUpgradePriceFromTruckType:(TruckType)truckTypeFrom;

- (BOOL)canAcquireContractByPlayer:(SPEPlayer*)player contract:(SPEContract*)contract error:(NSString**)error;
- (NSInteger)acquireContract:(SPEContract *)contract byPlayer:(SPEPlayer*)player;
- (BOOL)canLoadContract:(SPEContract *)contract;
- (void)loadContract:(SPEContract *)contract;
- (void)unloadContract:(SPEContract *)contract;
- (void)cancelContract:(SPEContract*)contract;
//util
- (NSUInteger)cardsLeftInDeck;
- (CurrencyCode)getCurrencyCode;
- (SPENode*)getRandomCityWithoutPlayer;

//these must be executed in this order:
- (void)rollDice;
- (NSArray *)resolveResult;
- (BOOL)endTurn; //returns true if game ended

//AI
- (NSArray*)AIGetBestComboWithForce:(BOOL)force forPlayer:(SPEPlayer*)player;
- (NSArray*)AIGetBestComboForOwned:(BOOL)owned targets:(NSArray**)targets withForce:(BOOL)force forPlayer:(SPEPlayer*)player;
- (SPENode*)AIGetDestination;
- (NSArray*)AIAcceptableDiversionFromContract:(SPEContract*)diversionFromContract toContract:(SPEContract*)diversionToContract forPlayer:(SPEPlayer*)player;

//localization
#define R_ALERT_CANT_ACQUIRE_MORE_CONTRACTS NSLocalizedStringFromTable(@"R_ALERT_CANT_ACQUIRE_MORE_CONTRACTS", @"SPEBoardViewController",  @"Can't acquire\nmore contracts! -- when user tries to acquire or start auction and already has maximum of contracts")

#define R_ALERT_CANT_ACQUIRE_TOO_LARGE NSLocalizedStringFromTable(@"R_ALERT_CANT_ACQUIRE_TOO_LARGE", @"SPEBoardViewController",  @"Your truck is not big enough")


// ----
#define R_Belgrade NSLocalizedStringFromTable(@"R_Belgrade", @"SPEGameEngine", @"R_Belgrade")
#define R_Hamburg NSLocalizedStringFromTable(@"R_Hamburg", @"SPEGameEngine", @"R_Hamburg")
#define R_Stockholm NSLocalizedStringFromTable(@"R_Stockholm", @"SPEGameEngine", @"R_Stockholm")
#define R_Sofia NSLocalizedStringFromTable(@"R_Sofia", @"SPEGameEngine", @"R_Sofia")
#define R_Budapest NSLocalizedStringFromTable(@"R_Budapest", @"SPEGameEngine", @"R_Budapest")
#define R_Zurich NSLocalizedStringFromTable(@"R_Zurich", @"SPEGameEngine", @"R_Zurich")
#define R_Athens NSLocalizedStringFromTable(@"R_Athens", @"SPEGameEngine", @"R_Athens")
#define R_Krakow NSLocalizedStringFromTable(@"R_Krakow", @"SPEGameEngine", @"R_Krakow")
#define R_Warsaw NSLocalizedStringFromTable(@"R_Warsaw", @"SPEGameEngine", @"R_Warsaw")
#define R_Rome NSLocalizedStringFromTable(@"R_Rome", @"SPEGameEngine", @"R_Rome")
#define R_Milan NSLocalizedStringFromTable(@"R_Milan", @"SPEGameEngine", @"R_Milan")
#define R_Berlin NSLocalizedStringFromTable(@"R_Berlin", @"SPEGameEngine", @"R_Berlin")
#define R_Riga NSLocalizedStringFromTable(@"R_Riga", @"SPEGameEngine", @"R_Riga")
#define R_Lisbon NSLocalizedStringFromTable(@"R_Lisbon", @"SPEGameEngine", @"R_Lisbon")
#define R_Bordeaux NSLocalizedStringFromTable(@"R_Bordeaux", @"SPEGameEngine", @"R_Bordeaux")
#define R_Bucharest NSLocalizedStringFromTable(@"R_Bucharest", @"SPEGameEngine", @"R_Bucharest")
#define R_Paris NSLocalizedStringFromTable(@"R_Paris", @"SPEGameEngine", @"R_Paris")
#define R_Seville NSLocalizedStringFromTable(@"R_Seville", @"SPEGameEngine", @"R_Seville")
#define R_Zagreb NSLocalizedStringFromTable(@"R_Zagreb", @"SPEGameEngine", @"R_Zagreb")
#define R_Vienna NSLocalizedStringFromTable(@"R_Vienna", @"SPEGameEngine", @"R_Vienna")
#define R_Helsinki NSLocalizedStringFromTable(@"R_Helsinki", @"SPEGameEngine", @"R_Helsinki")
#define R_Split NSLocalizedStringFromTable(@"R_Split", @"SPEGameEngine", @"R_Split")
#define R_Vilnius NSLocalizedStringFromTable(@"R_Vilnius", @"SPEGameEngine", @"R_Vilnius")
#define R_Bilbao NSLocalizedStringFromTable(@"R_Bilbao", @"SPEGameEngine", @"R_Bilbao")
#define R_Munich NSLocalizedStringFromTable(@"R_Munich", @"SPEGameEngine", @"R_Munich")
#define R_Gothenburg NSLocalizedStringFromTable(@"R_Gothenburg", @"SPEGameEngine", @"R_Gothenburg")
#define R_London NSLocalizedStringFromTable(@"R_London", @"SPEGameEngine", @"R_London")
#define R_Prague NSLocalizedStringFromTable(@"R_Prague", @"SPEGameEngine", @"R_Prague")
#define R_Oslo NSLocalizedStringFromTable(@"R_Oslo", @"SPEGameEngine", @"R_Oslo")
#define R_Barcelona NSLocalizedStringFromTable(@"R_Barcelona", @"SPEGameEngine", @"R_Barcelona")
#define R_Lyon NSLocalizedStringFromTable(@"R_Lyon", @"SPEGameEngine", @"R_Lyon")
#define R_Copenhagen NSLocalizedStringFromTable(@"R_Copenhagen", @"SPEGameEngine", @"R_Copenhagen")
#define R_Frankfurt NSLocalizedStringFromTable(@"R_Frankfurt", @"SPEGameEngine", @"R_Frankfurt")
#define R_Amseterdam NSLocalizedStringFromTable(@"R_Amseterdam", @"SPEGameEngine", @"R_Amseterdam")
#define R_Porto NSLocalizedStringFromTable(@"R_Porto", @"SPEGameEngine", @"R_Porto")
#define R_Madrid NSLocalizedStringFromTable(@"R_Madrid", @"SPEGameEngine", @"R_Madrid")
#define R_Marseille NSLocalizedStringFromTable(@"R_Marseille", @"SPEGameEngine", @"R_Marseille")

#define R_SOMEWHERE NSLocalizedStringFromTable(@"R_SOMEWHERE",@"SPEGameEngine",@"somewhere")
#define R_FREE NSLocalizedStringFromTable(@"R_FREE",@"SPEGameEngine",@"free")

#define R_Fukuoka NSLocalizedStringFromTable(@"R_Fukuoka",@"SPEGameEngine",@"R_Fukuoka")
#define R_Saga NSLocalizedStringFromTable(@"R_Saga",@"SPEGameEngine",@"R_Saga")
#define R_Nagasaki NSLocalizedStringFromTable(@"R_Nagasaki",@"SPEGameEngine",@"R_Nagasaki")
#define R_Kumamoto NSLocalizedStringFromTable(@"R_Kumamoto",@"SPEGameEngine",@"R_Kumamoto")
#define R_Oita NSLocalizedStringFromTable(@"R_Oita",@"SPEGameEngine",@"R_Oita")
#define R_Yamaguchi NSLocalizedStringFromTable(@"R_Yamaguchi",@"SPEGameEngine",@"R_Yamaguchi")
#define R_Hiroshima NSLocalizedStringFromTable(@"R_Hiroshima",@"SPEGameEngine",@"R_Hiroshima")
#define R_Matsue NSLocalizedStringFromTable(@"R_Matsue",@"SPEGameEngine",@"R_Matsue")
#define R_Tattori NSLocalizedStringFromTable(@"R_Tattori",@"SPEGameEngine",@"R_Tattori")
#define R_Okayama NSLocalizedStringFromTable(@"R_Okayama",@"SPEGameEngine",@"R_Okayama")
#define R_Osaka NSLocalizedStringFromTable(@"R_Osaka",@"SPEGameEngine",@"R_Osaka")
#define R_Nara NSLocalizedStringFromTable(@"R_Nara",@"SPEGameEngine",@"R_Nara")
#define R_Kyoto NSLocalizedStringFromTable(@"R_Kyoto",@"SPEGameEngine",@"R_Kyoto")
#define R_Tsu NSLocalizedStringFromTable(@"R_Tsu",@"SPEGameEngine",@"R_Tsu")
#define R_Matsuyama NSLocalizedStringFromTable(@"R_Matsuyama",@"SPEGameEngine",@"R_Matsuyama")
#define R_Kochi NSLocalizedStringFromTable(@"R_Kochi",@"SPEGameEngine",@"R_Kochi")
#define R_Takamatsu NSLocalizedStringFromTable(@"R_Takamatsu",@"SPEGameEngine",@"R_Takamatsu")
#define R_Tokushima NSLocalizedStringFromTable(@"R_Tokushima",@"SPEGameEngine",@"R_Tokushima")
#define R_Nagoya NSLocalizedStringFromTable(@"R_Nagoya",@"SPEGameEngine",@"R_Nagoya")
#define R_Gifu NSLocalizedStringFromTable(@"R_Gifu",@"SPEGameEngine",@"R_Gifu")
#define R_Fukui NSLocalizedStringFromTable(@"R_Fukui",@"SPEGameEngine",@"R_Fukui")
#define R_Kanazawa NSLocalizedStringFromTable(@"R_Kanazawa",@"SPEGameEngine",@"R_Kanazawa")
#define R_Toyama NSLocalizedStringFromTable(@"R_Toyama",@"SPEGameEngine",@"R_Toyama")
#define R_Nagano NSLocalizedStringFromTable(@"R_Nagano",@"SPEGameEngine",@"R_Nagano")
#define R_Shizuoka NSLocalizedStringFromTable(@"R_Shizuoka",@"SPEGameEngine",@"R_Shizuoka")
#define R_Kofu NSLocalizedStringFromTable(@"R_Kofu",@"SPEGameEngine",@"R_Kofu")
#define R_Maebashi NSLocalizedStringFromTable(@"R_Maebashi",@"SPEGameEngine",@"R_Maebashi")
#define R_Niigata NSLocalizedStringFromTable(@"R_Niigata",@"SPEGameEngine",@"R_Niigata")
#define R_Yokohama NSLocalizedStringFromTable(@"R_Yokohama",@"SPEGameEngine",@"R_Yokohama")
#define R_Tokio NSLocalizedStringFromTable(@"R_Tokio",@"SPEGameEngine",@"R_Tokio")
#define R_Chiba NSLocalizedStringFromTable(@"R_Chiba",@"SPEGameEngine",@"R_Chiba")
#define R_Utsunomia NSLocalizedStringFromTable(@"R_Utsunomia",@"SPEGameEngine",@"R_Utsunomia")
#define R_Mito NSLocalizedStringFromTable(@"R_Mito",@"SPEGameEngine",@"R_Mito")
#define R_Fukushima NSLocalizedStringFromTable(@"R_Fukushima",@"SPEGameEngine",@"R_Fukushima")
#define R_Yamagata NSLocalizedStringFromTable(@"R_Yamagata",@"SPEGameEngine",@"R_Yamagata")
#define R_Sendai NSLocalizedStringFromTable(@"R_Sendai",@"SPEGameEngine",@"R_Sendai")
#define R_Akita NSLocalizedStringFromTable(@"R_Akita",@"SPEGameEngine",@"R_Akita")
#define R_Morioka NSLocalizedStringFromTable(@"R_Morioka",@"SPEGameEngine",@"R_Morioka")
#define R_Aomori NSLocalizedStringFromTable(@"R_Aomori",@"SPEGameEngine",@"R_Aomori")



@end
