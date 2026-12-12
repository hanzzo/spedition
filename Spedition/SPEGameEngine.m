//
//  SPEGameEngine.m
//  Spedition
//
//  Created by Hanzzo on 22.2.2014.
//  Copyright (c) 2014 Caputxa. All rights reserved.
//

#import "SPEGameEngine.h"

#define AI_RATING_THRESHOLD    60.0
#define AI_DIVERSION_THRESHOLD 0.5 //diverted route is acceptable to be (1+n)times longer

#define C_GAME_PLAYERS          @"C_GAME_PLAYERS"
#define C_GAME_USE_AUCTION      @"C_GAME_USE_AUCTION"
#define C_GAME_PLAYER_ON_TURN   @"C_GAME_PLAYER_ON_TURN"
#define C_GAME_PLAYERMOVED      @"C_GAME_PLAYERMOVED"
#define C_GAME_CUSTOMERS        @"C_GAME_CUSTOMERS"
#define C_GAME_OFFEREDCONTRACTS @"C_GAME_OFFEREDCONTRACTS"
#define C_GAME_NODES            @"C_GAME_NODES"
#define C_GAME_CARDLIMIT        @"C_GAME_CARDLIMIT"
#define C_GAME_CARDSUSED        @"C_GAME_CARDSUSED"
#define C_GAME_CLOSEDROAD       @"C_GAME_CLOSEDROAD"
#define C_GAME_MAPTYPE          @"C_GAME_MAPTYPE"
#define C_GAME_EXPIRING         @"C_GAME_EXPIRING"


@implementation SPEGameEngine 

int _die1=0;
int _die2=0;
int _result=0;

-(void)encodeWithCoder:(NSCoder *)aCoder
{
    [aCoder encodeObject:self.players forKey:C_GAME_PLAYERS];
    [aCoder encodeBool:self.useAuction forKey:C_GAME_USE_AUCTION];
    [aCoder encodeObject:self.playerOnTurn forKey:C_GAME_PLAYER_ON_TURN];
    [aCoder encodeBool:self.playerMoved forKey:C_GAME_PLAYERMOVED];
    [aCoder encodeObject:self.customers forKey:C_GAME_CUSTOMERS];
    [aCoder encodeObject:self.offeredContracts forKey:C_GAME_OFFEREDCONTRACTS];
    [aCoder encodeObject:self.nodes forKey:C_GAME_NODES];
    [aCoder encodeInteger:self.cardLimit forKey:C_GAME_CARDLIMIT];
    [aCoder encodeInteger:self.cardsUsed forKey:C_GAME_CARDSUSED];
    [aCoder encodeObject:self.closedRoad forKey:C_GAME_CLOSEDROAD];
    [aCoder encodeInteger:self.mapType forKey:C_GAME_MAPTYPE];
    [aCoder encodeInteger:self.contractExpiring forKey:C_GAME_EXPIRING];

}

-(id)initWithCoder:(NSCoder *)aDecoder
{
    self = [super init];
    if(self)
    {
        _players = [aDecoder decodeObjectForKey:C_GAME_PLAYERS];
        _useAuction = [aDecoder decodeBoolForKey:C_GAME_USE_AUCTION];
        _playerOnTurn = [aDecoder decodeObjectForKey:C_GAME_PLAYER_ON_TURN];
        _playerMoved = [aDecoder decodeBoolForKey:C_GAME_PLAYERMOVED];
        _customers = [aDecoder decodeObjectForKey:C_GAME_CUSTOMERS];
        _offeredContracts = [aDecoder decodeObjectForKey:C_GAME_OFFEREDCONTRACTS];
        _nodes = [aDecoder decodeObjectForKey:C_GAME_NODES];
        _cardLimit = [aDecoder decodeIntegerForKey:C_GAME_CARDLIMIT];
        _cardsUsed = [aDecoder decodeIntegerForKey:C_GAME_CARDSUSED];
        _closedRoad = [aDecoder decodeObjectForKey:C_GAME_CLOSEDROAD];
        _mapType =[aDecoder decodeIntegerForKey:C_GAME_MAPTYPE];
        _contractExpiring = [aDecoder decodeIntegerForKey:C_GAME_EXPIRING];

    }
    return self;
}

- (NSMutableArray *)plannedRoute
{
    if(!_plannedRoute) _plannedRoute = [[NSMutableArray alloc] init];
    return _plannedRoute;
}

- (NSMutableArray *)actualRoute
{
    if(!_actualRoute) _actualRoute = [NSMutableArray array];
    return _actualRoute;
}

- (NSArray *)rolledDice
{
    NSArray *retval = [[NSArray alloc] initWithObjects:[NSNumber numberWithInt:_die1], [NSNumber numberWithInt:_die2], nil ];
    return retval;
}



#pragma mark ----- initializers --------
- (id)init
{
    [NSException raise:@"Invalid game engine initialization"
                format:@"Game initialized incorrectly"];

    return nil;
}



- (id)initWithPlayers:(NSArray *)players
        withCustomers:(NSArray *)customers
            withMapType:(MapType)type
        withCardLimit:(NSUInteger)cardLimit
          withAuction:(BOOL)useAuction
         withExpiring:(NSInteger)useExpiring
{
    self = [super init];
    if(self)
    {
        if([players count] > 0 && [customers count] > 0)
        {
            self.players = players;
            self.customers = customers;
            self.mapType = type;
            switch(type)
            {
                case europe:
                    self.nodes = [self getNodesEurope2];
                    break;
                case unitedstates:
                    self.nodes = [self getNodesUSAEast];
                    break;
                case japan:
                    self.nodes = [self getNodesJapan];
                    break;
                default:
                    [NSException raise:@"undefined map type" format:@"undefined map type"];
            }
            self.cardLimit = cardLimit;
            self.useAuction = useAuction;
            self.contractExpiring = useExpiring;

            //set default players' positions (random node)
            for(SPEPlayer* p in self.players)
            {
                p.position = [self getRandomCityWithoutPlayer];


#ifdef DEBUGGING2 //----------------------------------------------------------------------------------------------------------
                if([p.name isEqualToString:@"x"])
                    p.position = [self.nodes valueForKey:@"KAN"];
                p.money = 190000;
#endif //----------------------------------------------------------------------------------------------------------

            }

            //first player plays first
            self.playerOnTurn = [self.players objectAtIndex:0]; //first player plays first

            //init offered contracts
            self.offeredContracts = [[NSMutableArray alloc] init];
            for(int o=0; o<GE_OFFERED_CONTRACTS; o++)
            {
                [self.offeredContracts addObject:[self newRandomContract]];
            }

#ifdef DEBUGGING2 //----------------------------------------------------------------------------------------------------------
            ((SPEContract*)[self.offeredContracts objectAtIndex:0]).fromNode = [self.nodes objectForKey:@"KAN"];
            ((SPEContract*)[self.offeredContracts objectAtIndex:0]).toNode = [self.nodes objectForKey:@"OKL"];
            ((SPEContract*)[self.offeredContracts objectAtIndex:0]).units = 6;
            ((SPEContract*)[self.offeredContracts objectAtIndex:0]).maxReward = 6000;
            ((SPEContract*)[self.offeredContracts objectAtIndex:0]).actualReward = 6000;

//            ((SPEContract*)[self.offeredContracts objectAtIndex:1]).fromNode = [self.nodes objectForKey:IDLYON];
//            ((SPEContract*)[self.offeredContracts objectAtIndex:1]).toNode = [self.nodes objectForKey:IDVILNIUS];
//            ((SPEContract*)[self.offeredContracts objectAtIndex:1]).units = 4;
//            ((SPEContract*)[self.offeredContracts objectAtIndex:1]).maxReward = 4000;
//            ((SPEContract*)[self.offeredContracts objectAtIndex:1]).actualReward = 4000;
//
//            ((SPEContract*)[self.offeredContracts objectAtIndex:2]).fromNode = [self.nodes objectForKey:IDBUCURESTI];
//            ((SPEContract*)[self.offeredContracts objectAtIndex:2]).toNode = [self.nodes objectForKey:IDATHENS];
//            ((SPEContract*)[self.offeredContracts objectAtIndex:2]).units = 1;
//            ((SPEContract*)[self.offeredContracts objectAtIndex:2]).maxReward = 600;
//            ((SPEContract*)[self.offeredContracts objectAtIndex:2]).actualReward = 600;
//
//            ((SPEContract*)[self.offeredContracts objectAtIndex:3]).fromNode = [self.nodes objectForKey:IDBUCURESTI];
//            ((SPEContract*)[self.offeredContracts objectAtIndex:3]).toNode = [self.nodes objectForKey:IDATHENS];
//            ((SPEContract*)[self.offeredContracts objectAtIndex:3]).units = 1;
//            ((SPEContract*)[self.offeredContracts objectAtIndex:3]).maxReward = 600;
//            ((SPEContract*)[self.offeredContracts objectAtIndex:3]).actualReward = 600;
//
//            ((SPEContract*)[self.offeredContracts objectAtIndex:4]).fromNode = [self.nodes objectForKey:IDBUCURESTI];
//            ((SPEContract*)[self.offeredContracts objectAtIndex:4]).toNode = [self.nodes objectForKey:IDATHENS];
//            ((SPEContract*)[self.offeredContracts objectAtIndex:4]).units = 1;
//            ((SPEContract*)[self.offeredContracts objectAtIndex:4]).maxReward = 600;
//            ((SPEContract*)[self.offeredContracts objectAtIndex:4]).actualReward = 600;
#endif //----------------------------------------------------------------------------------------------------------

        }
        else
        {
            [NSException raise:@"Invalid game engine initialization"
                        format:@"Game initialized incorrectly with players=%lu, customers=%lu", (unsigned long)[players count], (unsigned long)[customers count]];
        }
    }
    return self;
}

#pragma mark ----- game mechanics ------

- (void)rollDice
{
    _die1 = arc4random_uniform(GE_DICE) + 1;
    _die2 = arc4random_uniform(GE_DICE) + 1;

    //bonus die
    if(arc4random_uniform(100)<GE_BONUS_DIE_CHANCE)
    {
        _result = _die1 + _die2;
        self.usedBonusDice = YES;
    }
    else
    {
        _result = (GE_NUMBER_OF_DICE == 2? _die1+_die2 : _die1);
        self.usedBonusDice = NO;
    }

    int indexToGoTo = ((int)[self.plannedRoute count] - 1) - _result;
    if(indexToGoTo < 0) indexToGoTo = 0;
    SPENode *nodeToGoTo = [self.plannedRoute objectAtIndex:indexToGoTo];
    self.actualRoute = [self.playerOnTurn.position findRouteTo:nodeToGoTo];
    self.playerOnTurn.position = nodeToGoTo;
    self.playerMoved = YES;
}


- (NSArray *)resolveResult
{

    if(arc4random_uniform(100) < GE_CLOSED_ROAD_CHANCE) //n% chance of closing road
    {
        SPENode *randomNode;
        NSString *key;
        do
        {
            key = [self.nodes.allKeys objectAtIndex:arc4random_uniform((unsigned int)self.nodes.allKeys.count)];
            randomNode = [self.nodes objectForKey:key];
        } while (randomNode.isCity ||
                 [randomNode.name isEqualToString:@"Road 57"] ||
                 [randomNode.name isEqualToString:@"Road 31"] ||
                 [randomNode.name isEqualToString:@"Road 32"] ||
                 [randomNode.name isEqualToString:@"Road 22"] ||
                 [randomNode.name isEqualToString:@"Road 26"] ||
                 [randomNode.name isEqualToString:@"Road 2026"] ||
                 [randomNode.name isEqualToString:@"Road 2022"] ||
                 [randomNode.name isEqualToString:@"Road 2033"] ||
                 [randomNode.name isEqualToString:@"Road 2021"] ||
                 [randomNode.name isEqualToString:@"Road 1005"]);


        if(self.closedRoad)
        {
            [self.closedRoad openRoad];
        }

        self.closedRoad = randomNode;
        [randomNode closeRoad];
        self.roadJustClosedNear = [self findNearestCityNameFromNode:randomNode];

    }
    else
    {
        self.roadJustClosedNear = @"";
    }

    NSMutableArray *settledUnloaded = [NSMutableArray array];
    NSMutableArray *settledLoadable = [NSMutableArray array];
    //NSMutableArray *settledExpired = [NSMutableArray array];

    SPENode *nodeToGoTo = [self.actualRoute objectAtIndex:0];

    for(SPEContract *c in self.playerOnTurn.contracts)
    {
        if(c.toNode == nodeToGoTo && c.isLoaded == YES) //check if there is anything to unload
        {
            [settledUnloaded addObject:c];
        }
        if(c.fromNode == nodeToGoTo && c.isLoaded == NO && c.isExpired == NO) //chekc loadable contracts
        {
            [settledLoadable addObject:c];
        }
        //v1.1
        //if(c.roundsLeft == 0 && !c.isLoaded)
        //{
        //    [settledExpired addObject:c];
        //}
    }
    return @[settledUnloaded, settledLoadable];
}

- (BOOL)endTurn
{
    int newPlayerIdx = (int)[self.players indexOfObject:self.playerOnTurn] + 1;
    if(newPlayerIdx > [self.players count]-1) newPlayerIdx = 0;
    self.playerOnTurn = [self.players objectAtIndex:newPlayerIdx];
    self.playerMoved = NO;

    for(SPEContract* contract in self.offeredContracts)
        [contract setAge: contract.age + 1];

    //----v1.1----
    if(self.contractExpiring >0)
    {
        for(SPEContract* contract in self.playerOnTurn.contracts)
        {
            if(!contract.isLoaded)
            {
                contract.roundsLeft--;
            }
        }
    }

    //-------------

    if([self.offeredContracts count] < GE_OFFERED_CONTRACTS)
    {
        int offeredCnt = (int)[self.offeredContracts count];
        for(int o=0; o<(GE_OFFERED_CONTRACTS - offeredCnt); o++) //..?
        {
            SPEContract* newFromDeck = [self newRandomContract];
            if(newFromDeck)
                [self.offeredContracts addObject:newFromDeck];
        }
    }

    BOOL allIsTooOld = NO;
    //NSLog(@"@@@@@@@@@@@ Cards used=%d, left in deck=%d", self.cardsUsed, self.cardsLeftInDeck);
    if([self.offeredContracts count] <= GE_MAX_ACQ_CONTRACTS && self.cardsLeftInDeck == 0)
    {
        for(SPEContract* oc in self.offeredContracts)
        {
            if(oc.age < GE_MAX_AGE_OF_OFFER)
            {
                allIsTooOld = NO;
                break;
            }
            allIsTooOld = YES;
        }
    }
    //NSLog(@"@@@@@@@@@@@@ allistooold=%d",allIsTooOld);

    if([self.playerOnTurn.contracts count]==0 && ([self.offeredContracts count]==0 || allIsTooOld)) //no more contracts, and hit player with no contracts
    {
        return YES; //end game
    }
    else
    {
        return NO;
    }

}

#pragma mark ----- game actions -----
-(NSInteger)getUpgradePriceFromTruckType:(TruckType)truckTypeFrom
{
    NSInteger prc = 0;
    if(self.playerOnTurn.truckType == van)   prc = GE_TRUCK_PRICE * self.cardLimit / [self.players count];
    if(self.playerOnTurn.truckType == truck) prc = GE_TRAILER_PRICE * self.cardLimit / [self.players count];
    if(self.playerOnTurn.truckType == trailer) prc = NSIntegerMax;

    return prc;
}

-(BOOL)canReplaceTruck
{
    return [self getUpgradePriceFromTruckType:self.playerOnAuctionTurn.truckType] <= self.playerOnTurn.money;
}

-(void)replaceTruckWithNewTruck
{

    self.playerOnTurn.money -= [self getUpgradePriceFromTruckType:self.playerOnAuctionTurn.truckType];
    self.playerOnTurn.truckType = self.playerOnTurn.truckType==van? truck:trailer;
}

- (BOOL)canAcquireContractByPlayer:(SPEPlayer *)player contract:(SPEContract*)c error:(NSString *__autoreleasing *)error
{
    if([player.contracts count] >= GE_MAX_ACQ_CONTRACTS)
    {
        *error = R_ALERT_CANT_ACQUIRE_MORE_CONTRACTS;
        return NO;
    }
    else if(player.capacity < c.units)
    {
        *error = R_ALERT_CANT_ACQUIRE_TOO_LARGE;
        return NO;
    }
    else return YES;
}

- (NSInteger)acquireContract:(SPEContract *)contract byPlayer:(SPEPlayer *)player
{
    contract.isSold = YES;
    contract.age = 999; //to get rid of new badge
    contract.roundsLeft = self.contractExpiring > 0? self.contractExpiring : 999; //initial rounds left

    [player.contracts addObject:contract];
    [self.offeredContracts removeObject:contract];

    if(contract.fromNode == self.playerOnTurn.position && player == self.playerOnTurn) //immediately loadable?
        return GE_IMMEDIATELY_LOADABLE;
    else if(player.position == contract.fromNode)
        return GE_LOADABLE_LATER;
    else
        return GE_NOT_LOADABLE;
}

- (SPEContract *)newRandomContract
{
    self.cardsUsed++;
    if(self.cardsUsed > self.cardLimit)
    {
        self.cardsUsed = self.cardLimit;
        return nil;
    }
    SPEContract *contract = [[SPEContract alloc] init];

    //which customer:
    int r = 1 + arc4random()%100;
    for(SPECustomer *cust in self.customers)
    {
        if(r >= cust.lowerRange && r <= cust.upperRange)
        {
            contract.customer = cust;
            break;
        }
    }

    //destinations:
    SPENode *randomFrom;
    SPENode *randomTo;
    do
    {
        NSString *key;
        do
        {
            key = [self.nodes.allKeys objectAtIndex:arc4random_uniform((unsigned int)self.nodes.allKeys.count)];
            randomFrom = [self.nodes objectForKey:key];

            //
            //randomFrom = [self.nodes objectForKey:@"NAG"];

        } while (!randomFrom.isCity);

        do
        {
            key = [self.nodes.allKeys objectAtIndex:arc4random_uniform((unsigned int)self.nodes.allKeys.count)];
            randomTo = [self.nodes objectForKey:key];

            //
            //randomTo = [self.nodes objectForKey:@"AOM"];
        } while (!randomTo.isCity);

        int distance = (int)[[randomFrom findRouteTo:randomTo] count];
        if(distance)
        {
            contract.fromNode = randomFrom;
            contract.toNode = randomTo;
            contract.units = arc4random_uniform((int)[self getMaxUnits]) + 1;
            float minCondRnd = (float)distance/(GE_DICE/1.5) + 1.0;
            float perc = (1.0 + arc4random_uniform(GE_MAX_BONUS_PERCENT)/100.0); //random bonus to price, up to GE_MAX_BONUS_PERCENT%
            float condRnd = (minCondRnd * perc);
            contract.conditonRounds = condRnd;
            float max = ((GE_REWARD_MULTIPLIER * distance) * (contract.units/(float)GE_MAX_CONTRACT_UNITS) * perc); // + (GE_REWARD_MULTIPLIER*(1/perc)) ;
            contract.maxReward = max;
            contract.actualReward = max;
        }

    } while (randomFrom == randomTo);
    
    return contract;
}

- (NSUInteger)getMaxUnits
{
    NSUInteger max = 0;

    for (SPEPlayer* p in self.players)
    {
        if(p.capacity >= GE_MAX_CONTRACT_UNITS)
            return GE_MAX_CONTRACT_UNITS;
        if(p.capacity > max)
            max = p.capacity;
    }

    return max;

}

- (BOOL)canLoadContract:(SPEContract *)contract
{
    return (!contract.isLoaded && contract.units + self.playerOnTurn.loadedCargo <= self.playerOnTurn.capacity);
}

- (void)loadContract:(SPEContract *)contract
{
    if([self canLoadContract:contract])
    {
        if(contract.isLoaded)
        {
            [NSException raise:@"CAN'T LOAD" format:@">> ALREADY LOADED <<"];
        }
        else
        {
            contract.isLoaded = YES;
        }
        self.playerOnTurn.loadedCargo += contract.units;
    }
    else
    {
        [NSException raise:@"CAN'T LOAD" format:@">> TRUCK FULL <<"];
    }
}

- (void) unloadContract:(SPEContract *)contract
{
    if(self.playerOnTurn.position == contract.toNode)
    {
        contract.isLoaded = NO;
        contract.isDelivered = YES;
        self.playerOnTurn.loadedCargo -= contract.units;
        self.playerOnTurn.money += contract.actualReward;
        [self.playerOnTurn.contracts removeObject:contract];
    }
    else
    {
        [NSException raise:@"CAN'T UNLOAD" format:@">> PLAYER DEST NOT EQUAL TO CONTRACT DEST <<"];
    }
}

-(void)cancelContract:(SPEContract *)contract
{
    [self.playerOnTurn.contracts removeObject:contract];
}

#pragma mark ------------------------------- Utilities -------------------------------------


-(CurrencyCode)getCurrencyCode
{
    if(self.mapType == europe)
        return EUR;
    else if(self.mapType == unitedstates)
        return USD;
    else if(self.mapType == japan)
        return JPY;
    else
        return NONE;

}
-(SPENode*)getRandomCityWithoutPlayer
{
    SPENode* retval;
    do
    {
        retval = [[self.nodes allValues] objectAtIndex:arc4random_uniform((int)[self.nodes count])];

    }
    while(!retval.isCity || [self isNodeOccupied:retval]);

    return retval;
}

-(BOOL)isNodeOccupied:(SPENode*)node
{
    for (SPEPlayer* p in self.players)
    {
        if(p.position == node)
            return YES;
    }
    return NO;
}

-(NSUInteger)cardsLeftInDeck
{
    return self.cardLimit - self.cardsUsed;
}

- (NSString*)findNearestCityNameFromNode:(SPENode*)node
{
    for(SPENode* adj in node.adjNodes)
    {
        if(adj.isCity) return adj.name;
    }

    for(SPENode* adj in node.adjNodes)
    {
        for(SPENode* adj2 in adj.adjNodes)
        {
            if(adj2.isCity) return adj2.name;
        }
    }

    for(SPENode* adj in node.adjNodes)
    {
        for(SPENode* adj2 in adj.adjNodes)
        {
            for(SPENode* adj3 in adj2.adjNodes)
            {
                if(adj3.isCity) return adj3.name;
            }
        }
    }

    return R_SOMEWHERE;
}

#pragma mark ------------------------------- AI -------------------------------------

- (SPENode*)AIGetDestination
{
    //NSLog(@"AI: ############ AIGetDestination ###########");

    BOOL gotSomethingOnBoard = NO;

    SPEContract* unloadCandidate;
    SPEContract* loadCandidate;
    SPEContract* diversionCandidate;

    for(SPEContract* c in self.playerOnTurn.contracts)
    {
        if(c.isLoaded)
        {
            gotSomethingOnBoard = YES;
            if(unloadCandidate)
            {
                if([[self.playerOnTurn.position findRouteTo:c.toNode] count] < [[self.playerOnTurn.position findRouteTo:unloadCandidate.toNode] count])
                {
                    unloadCandidate = c;
                    //distanceToNearestUnload = [[self.playerOnTurn.position findRouteTo:c.toNode] count];
                }
            }
            else
            {
                unloadCandidate = c;
            }
        }
        else
        {
            if(loadCandidate)
            {
                if([[self.playerOnTurn.position findRouteTo:c.fromNode] count] < [[self.playerOnTurn.position findRouteTo:loadCandidate.fromNode] count])
                {
                    loadCandidate = c;
                    //distanceToNearestLoad = [[self.playerOnTurn.position findRouteTo:c.fromNode] count];
                }
            }
            else
            {
                loadCandidate = c;
            }
        }
    }

    if(gotSomethingOnBoard)
    {
        //NSLog(@"AI: got something on board, unloadCandidate= %@", unloadCandidate);

        //find possible diversion
        NSUInteger distUnload = [[self.playerOnTurn.position findRouteTo:unloadCandidate.toNode] count];
        NSUInteger distDivers;
        NSUInteger minDistDivers = 9999;
        NSArray *bestDiversion;

        for(SPEContract* div in self.playerOnTurn.contracts)
        {
            if(div != unloadCandidate) //check all other contracts for diversion
            {
                NSArray *diversion = [self AIAcceptableDiversionFromContract:unloadCandidate toContract:div forPlayer:self.playerOnTurn];
                if(diversion)
                {
                    distDivers = [[self.playerOnTurn.position findRouteTo:div.fromNode] count];
                    if(distDivers < distUnload && distDivers < minDistDivers)
                    {
                        minDistDivers = distDivers;
                        bestDiversion = diversion;
                        diversionCandidate = div;
                        //NSLog(@"AI: ..and found diversion! contract=%@ mindistdivers= %lu", div, (unsigned long)minDistDivers);
                        //NSLog(@"DIVERSION: %@",diversion);
                    }
                }
            }
        }

        if(diversionCandidate)
        {
            if(diversionCandidate.isLoaded)
                if(diversionCandidate.toNode == [bestDiversion objectAtIndex:0])
                    return unloadCandidate.toNode; //if diversion toNode is at the end of queue (index 0), then do not return it. return unloadCandidate's toNode first
                else
                    return diversionCandidate.toNode; //otherwise ok.
            else
                return diversionCandidate.fromNode; //diversion not loaded yet, go get it!
        }
        else
            return unloadCandidate.toNode; //no diversion whatsoever, simply go get rid of current load
    }
    else
    {
        //NSLog(@"AI: i'm empty... loadCandidate= %@", loadCandidate);
        //return loadCandidate.fromNode;
        //FIX --------#025--------
        // handle diversion combos when empty; previous statement is picking nearest load instead, which is wrong
        NSArray* targetContracts;
        [self AIGetBestComboForOwned:YES targets:&targetContracts withForce:NO forPlayer:self.playerOnTurn];
        for(SPEContract* tgt in targetContracts)
        {
            //NSLog(@"Target: %@", tgt);
            return tgt.fromNode;
        }
        //--- end fix #025

        return loadCandidate.fromNode; //should not happen..
    }
}



- (NSArray*)AIGetBestComboWithForce:(BOOL)force forPlayer:(SPEPlayer *)player
{
    return [self AIGetBestComboForOwned:NO targets:nil withForce:force forPlayer:player];
}

- (NSArray*)AIGetBestComboForOwned:(BOOL)owned targets:(NSArray**)targets withForce:(BOOL)force forPlayer:(SPEPlayer *)player
{
    //NSLog(@"##### AI thinking ...");

    NSArray* possibleDestinations;
    NSInteger bestRatedComboIndex = -1;
    float bestRating = 0.0;

    BOOL foundDiversion = NO;
    float bestDiversionRating = 0.0;
    NSInteger bestDiversionIndex = -1;

    //------- get all possible combos
    //NSLog(@"AI: get all possible combos (owned=%d)", owned);
    NSArray *allContractsUnfiltered;
    NSArray *allContracts;
    if(owned)
    {
        allContractsUnfiltered = player.contracts;
    }
    else
    {
        allContractsUnfiltered = [self.offeredContracts arrayByAddingObjectsFromArray:player.contracts];
    }
    if(!allContractsUnfiltered) return nil;


    NSPredicate *predCapa = [NSPredicate predicateWithFormat:@"units <= %d", player.capacity];
    allContracts = [allContractsUnfiltered filteredArrayUsingPredicate:predCapa];

    NSMutableArray* combos = [NSMutableArray array];
    //NSMutableArray* diversionFlags = [NSMutableArray array];

    NSInteger tot = [allContracts count];
    //NSLog(@"AI: tot=%lu", (unsigned long)tot);

    if(tot==1)
    {
        //NSLog(@"AI: add single combo 0");
        [combos addObject:@[[allContracts objectAtIndex:0]]];
    }

    NSInteger x;
    for (x=0; x<=(tot-1); x++)
    {
        //NSLog(@"AI: add single combo (%lu)",(unsigned long)x);
        [combos addObject:@[[allContracts objectAtIndex:x]]];
        for (NSInteger y=(x+1); y<tot; y++)
        {
            for (NSInteger z=y; z<tot; z++)
            {
                if(z>y)
                {
                    //NSLog(@"AI: add 3-combo (%lu %lu %lu)", (unsigned long)x,(unsigned long)y,(unsigned long)z);
                    [combos addObject:@[[allContracts objectAtIndex:x], [allContracts objectAtIndex:y], [allContracts objectAtIndex:z]]];
                }
                else
                {
                    //NSLog(@"AI: add 2-combo (%lu %lu)",(unsigned long)x,(unsigned long)y);
                    [combos addObject:@[[allContracts objectAtIndex:x], [allContracts objectAtIndex:y]]];
                }
            }
        }
    }

    //------- check for possible group candidate
    for(NSArray* combo in combos)
    {
        //-----------------------------------------------------------------------------------------------------------------------
        if([combo count]==3)
        {
            //NSLog(@"AI: analyzing 3-combo");
            NSUInteger dist = 0;
            float rating = 0.0;
            NSArray* targets;

            SPEContract* c1 = (SPEContract*)[combo objectAtIndex:0];
            SPEContract* c2 = (SPEContract*)[combo objectAtIndex:1];
            SPEContract* c3 = (SPEContract*)[combo objectAtIndex:2];

            if(owned && (c1.isLoaded || c2.isLoaded || c3.isLoaded)) //if any contract from this combo is already loaded, then finish this combo first at all costs
            {
                rating += 10000.0;
            }

            //NSLog(@"AI: contracts in combo: %@-%@ %@-%@ %@-%@ ", c1.fromNode.name, c1.toNode.name, c2.fromNode.name, c2.toNode.name, c3.fromNode.name, c3.toNode.name);

            NSUInteger totalReward = c1.actualReward + c2.actualReward + c3.actualReward;

            if(c1.fromNode == c2.fromNode && c1.units + c2.units <= player.capacity)
            {
                //NSLog(@"AI: possible group, (%@-%@ + %@-%@) + %@-%@", c1.fromNode.name, c1.toNode.name, c2.fromNode.name, c2.toNode.name, c3.fromNode.name, c3.toNode.name);
                dist = [self AIGetDistanceForPossibleGroupFromContract1:c1
                                                              contract2:c2
                                                              contract3:c3
                                                                targets:&targets
                                                              forPlayer:player];

            }
            else if(c1.fromNode == c3.fromNode && c1.units + c3.units <= player.capacity)
            {
                //NSLog(@"AI: possible group, (%@-%@ + %@-%@) + %@-%@", c1.fromNode.name, c1.toNode.name, c3.fromNode.name, c3.toNode.name, c2.fromNode.name, c2.toNode.name);
                dist = [self AIGetDistanceForPossibleGroupFromContract1:c1
                                                              contract2:c3
                                                              contract3:c2
                                                                targets:&targets
                                                              forPlayer:player];

            }
            else if(c2.fromNode == c3.fromNode && c2.units + c3.units <= player.capacity)
            {
                //NSLog(@"AI: possible group, (%@-%@ + %@-%@) + %@-%@", c2.fromNode.name, c2.toNode.name, c3.fromNode.name, c3.toNode.name, c1.fromNode.name, c1.toNode.name);
                dist = [self AIGetDistanceForPossibleGroupFromContract1:c2
                                                              contract2:c3
                                                              contract3:c1
                                                                targets:&targets
                                                              forPlayer:player];
            }


            if(dist > 0)
            {
                rating += totalReward/dist;
                rating *= 2.0;
            }

            if(dist == 0)
            {
                //no suitable group found
                //NSLog(@"AI: no suitable group found, find distance (6 variations)");

                NSUInteger c1Dist = [[c1.fromNode findRouteTo:c1.toNode] count];
                NSUInteger c2Dist = [[c2.fromNode findRouteTo:c2.toNode] count];
                NSUInteger c3Dist = [[c3.fromNode findRouteTo:c3.toNode] count];
                NSUInteger contractsDist = c1Dist + c2Dist + c3Dist;

                NSUInteger getToC1dist = [[player.position findRouteTo:c1.fromNode] count];
                NSUInteger getToC2dist = [[player.position findRouteTo:c2.fromNode] count];
                NSUInteger getToC3dist = [[player.position findRouteTo:c3.fromNode] count];


                NSUInteger minDist = 0;

                NSUInteger d1 = getToC1dist + contractsDist + [[c1.toNode findRouteTo:c2.fromNode] count] + [[c2.toNode findRouteTo:c3.fromNode] count];
                minDist = d1;
                targets = @[c1,c2,c3];

                NSUInteger d2 = getToC1dist + contractsDist + [[c1.toNode findRouteTo:c3.fromNode] count] + [[c3.toNode findRouteTo:c2.fromNode] count];
                if(d2<minDist)
                {
                    minDist=d2;
                    targets = @[c1,c3,c2];
                }

                NSUInteger d3 = getToC2dist + contractsDist + [[c2.toNode findRouteTo:c1.fromNode] count] + [[c1.toNode findRouteTo:c3.fromNode] count];
                if(d3<minDist)
                {
                    minDist=d3;
                    targets = @[c2,c1,c3];
                }

                NSUInteger d4 = getToC2dist + contractsDist + [[c2.toNode findRouteTo:c3.fromNode] count] + [[c3.toNode findRouteTo:c1.fromNode] count];
                if(d4<minDist)
                {
                    minDist=d4;
                    targets = @[c2,c3,c1];
                }

                NSUInteger d5 = getToC3dist + contractsDist + [[c3.toNode findRouteTo:c1.fromNode] count] + [[c1.toNode findRouteTo:c2.fromNode] count];
                if(d5<minDist)
                {
                    minDist=d5;
                    targets = @[c3,c1,c2];
                }

                NSUInteger d6 = getToC3dist + contractsDist + [[c3.toNode findRouteTo:c2.fromNode] count] + [[c2.toNode findRouteTo:c1.fromNode] count];
                if(d6<minDist)
                {
                    minDist=d6;
                    targets = @[c3,c2,c1];
                }

                //NSLog(@"AI: variation 1: distance = %lu", (unsigned long)d1);
                //NSLog(@"AI: variation 2: distance = %lu", (unsigned long)d2);
                //NSLog(@"AI: variation 3: distance = %lu", (unsigned long)d3);
                //NSLog(@"AI: variation 4: distance = %lu", (unsigned long)d4);
                //NSLog(@"AI: variation 5: distance = %lu", (unsigned long)d5);
                //NSLog(@"AI: variation 6: distance = %lu", (unsigned long)d6);

                dist = minDist;
                //NSLog(@"AI: best distance = %lu", (unsigned long)dist);
                rating += totalReward/dist;
            }

            //NSLog(@"AI: if best so far, save rating = %f",rating);

            if(rating > bestRating)
            {
                bestRating = rating;
                bestRatedComboIndex = [combos indexOfObject:combo];
                possibleDestinations = targets;
            }
        }
        //-----------------------------------------------------------------------------------------------------------------------
        else if([combo count]==2)
        {
            //NSLog(@"AI: analyzing 2-combo");
            NSUInteger dist = 0;
            float rating = 0.0;
            NSArray* targets;

            SPEContract* c1 = (SPEContract*)[combo objectAtIndex:0];
            SPEContract* c2 = (SPEContract*)[combo objectAtIndex:1];

            if(owned && (c1.isLoaded || c2.isLoaded)) //if any contract from this combo is already loaded, then finish this combo first at all costs
            {
                rating += 10000.0;
            }

            //NSLog(@"AI: contracts in combo: %@-%@ %@-%@ ", c1.fromNode.name, c1.toNode.name, c2.fromNode.name, c2.toNode.name);

            NSUInteger totalReward = c1.actualReward + c2.actualReward ;

            if(c1.fromNode == c2.fromNode && c1.units + c2.units <= player.capacity)
            {
                //NSLog(@"AI: possible group, %@-%@ + %@-%@", c1.fromNode.name, c1.toNode.name, c2.fromNode.name, c2.toNode.name);
                dist = [self AIGetDistanceForPossibleGroupFromContract1:c1
                                                              contract2:c2
                                                                targets:&targets
                                                              forPlayer:player];

            }
            else // ----- not one-place-load combo, check diversion combo
            {
                NSArray *diversion = nil;
                if((diversion = [self AIAcceptableDiversionFromContract:c1 toContract:c2 forPlayer:player]))
                    targets = @[c1, c2];
                else if((diversion = [self AIAcceptableDiversionFromContract:c2 toContract:c1 forPlayer:player]))
                    targets = @[c2, c1];

                if(diversion)
                {
                    //NSLog(@"AI: found diversion combo");
                    dist = [diversion count] + [[player.position findRouteTo:[diversion lastObject]] count];

                    if (bestDiversionRating < (totalReward/dist))
                    {
                        bestDiversionRating = totalReward/dist;
                        bestDiversionIndex = [combos indexOfObject:combo];
                    }

                    if(!([player.contracts containsObject:c1] && [player.contracts containsObject:c2]))
                        foundDiversion = YES;
                }
                else
                {
                    //NSLog(@"AI: diversion not possible with current threshold");
                }
            }

            if(dist > 0)
            {
                rating += totalReward/dist;
                rating *= 2.0;
            }

            if(dist == 0)
            {
                //no possible group found
                //NSLog(@"AI: no suitable group found, find distance (2 variations)");

                NSUInteger c1Dist = [[c1.fromNode findRouteTo:c1.toNode] count];
                NSUInteger c2Dist = [[c2.fromNode findRouteTo:c2.toNode] count];
                NSUInteger contractsDist = c1Dist + c2Dist;

                NSUInteger getToC1dist = [[player.position findRouteTo:c1.fromNode] count];
                NSUInteger getToC2dist = [[player.position findRouteTo:c2.fromNode] count];

                NSUInteger d1 = getToC1dist + contractsDist + [[c1.toNode findRouteTo:c2.fromNode] count];
                NSUInteger d2 = getToC2dist + contractsDist + [[c2.toNode findRouteTo:c1.fromNode] count] ;
                //NSLog(@"AI: variation 1: distance = %lu", (unsigned long)d1);
                //NSLog(@"AI: variation 2: distance = %lu", (unsigned long)d2);

                if(d1 < d2)
                {
                    dist = d1;
                    targets = @[c1,c2];
                }
                else
                {
                    dist = d2;
                    targets = @[c2,c1];
                }


                rating += totalReward/dist;
                //NSLog(@"AI: best distance = %lu", (unsigned long)dist);
            }

            //NSLog(@"AI: if best so far, save rating = %f",rating);

            if(rating > bestRating)
            {
                bestRating = rating;
                bestRatedComboIndex = [combos indexOfObject:combo];
                possibleDestinations = targets;
            }

        }
        //-----------------------------------------------------------------------------------------------------------------------
        else
        {
            //"combo" contains single contract, just get rating
            //NSLog(@"AI: single combo");

            float rating = 0.0;

            SPEContract* contract1 = (SPEContract*)[combo objectAtIndex:0];
            if(owned && contract1.isLoaded) //if  contract  is already loaded, then finish this  first at all costs
            {
                rating += 10000.0;
            }
            //NSLog(@"AI: contracts in combo: %@-%@", contract1.fromNode.name, contract1.toNode.name);

            NSUInteger getToStart = [[player.position findRouteTo:contract1.fromNode] count];
            NSUInteger distance = [[contract1.fromNode findRouteTo:contract1.toNode] count] + getToStart;
            rating +=  contract1.actualReward / distance;

            //NSLog(@"AI: if best so far, save rating = %f",rating);
            if(rating > bestRating)
            {
                bestRating = rating;
                bestRatedComboIndex = [combos indexOfObject:combo];
                possibleDestinations = @[contract1];
            }
        }
        //-----------------------------------------------------------------------------------------------------------------------
    }

    if(owned)
    {//only set targets when asking for owned-bestcombo (to get destination)
        *targets = [NSArray arrayWithArray:possibleDestinations];
    }

    NSArray* retval = nil;

    if((([player.contracts count] > 0 && !owned) || !combos) && !force)
    {
        //NSLog(@"getbestcombo: Returning nil");
        retval = nil;
    }
    else
    {
        if(bestRatedComboIndex == -1 || bestRating < AI_RATING_THRESHOLD)
        {
            //NSLog(@"getbestcombo: bestrating=%f bestRatedComboIndex == -1, Returning nil", bestRating);
            retval = nil;
        }
        else
        {
            //NSLog(@"getbestcombo: Best rating=%f Returning %@", bestRating, (NSArray*)[combos objectAtIndex:bestRatedComboIndex]);
            retval = [combos objectAtIndex:bestRatedComboIndex];
        }
    }

    if(!retval && foundDiversion) //for already-loaded cases
    {
        retval = [combos objectAtIndex:bestDiversionIndex];
    }

    return retval;
}

-(NSArray*)AIAcceptableDiversionFromContract:(SPEContract*)diversionFromContract toContract:(SPEContract*)diversionToContract forPlayer:(SPEPlayer*)player
{

    NSArray* embracingRoute = [diversionFromContract.fromNode findRouteTo:diversionFromContract.toNode];

    NSArray* divertedRoute1 = [diversionFromContract.fromNode findRouteTo:diversionFromContract.toNode
                                                                     via:diversionToContract.fromNode
                                                                    via2:diversionToContract.toNode];

    NSArray* divertedRoute2 = [diversionFromContract.fromNode findRouteTo:diversionToContract.toNode
                                                                     via:diversionToContract.fromNode
                                                                    via2:diversionFromContract.toNode];


    BOOL acceptableDiversion1 = ([embracingRoute count] + AI_DIVERSION_THRESHOLD*[embracingRoute count]) >= [divertedRoute1 count];
    BOOL acceptableDiversion2 = ([embracingRoute count] + AI_DIVERSION_THRESHOLD*[embracingRoute count]) >= [divertedRoute2 count];

    BOOL enoughCapacity = player.capacity >= (diversionFromContract.units + diversionToContract.units);
    enoughCapacity = enoughCapacity && ! (!diversionToContract.isLoaded && (player.capacity-player.loadedCargo) < diversionToContract.units);
    enoughCapacity = enoughCapacity && ! (!diversionFromContract.isLoaded && (player.capacity-player.loadedCargo) < diversionFromContract.units);

    if((acceptableDiversion1 || acceptableDiversion2) && enoughCapacity )
    {
        if(acceptableDiversion1)
            return divertedRoute1;
        else
            return divertedRoute2;
    }
    else
    {
        return nil;
    }
}

-(NSUInteger)AIGetDistanceForPossibleGroupFromContract1:(SPEContract*)contract1 contract2:(SPEContract*)contract2 contract3:(SPEContract*)contract3 targets:(NSArray**)targets forPlayer:(SPEPlayer*)player
{

    //get ungroupped distance:
    NSUInteger c1 = [[contract1.fromNode findRouteTo:contract1.toNode] count];
    NSUInteger c2 = [[contract1.toNode findRouteTo:contract2.fromNode] count];
    NSUInteger c3 = [[contract2.fromNode findRouteTo:contract2.toNode] count];
    NSUInteger ungrouppedCount = c1+c2+c3 -2; /*give some advatage to ungroupped*/
    //NSLog(@"AI: (possible group 3-combo) ungrouped count = %lu", (unsigned long)ungrouppedCount);

    //get groupped count variations:
    NSUInteger grouppedCount1 = [[contract1.fromNode findRouteTo:contract1.toNode via:contract2.toNode] count];
    NSUInteger grouppedCount2 = [[contract1.fromNode findRouteTo:contract2.toNode via:contract1.toNode] count];
    //NSLog(@"AI: (possible group 3-combo) grouped counts = %lu %lu", (unsigned long)grouppedCount1, (unsigned long)grouppedCount2);

    //check if groupped is better:
    if(grouppedCount1 < ungrouppedCount && grouppedCount1 < grouppedCount2)
    {
        //NSLog(@"AI: (possible group 3-combo), >>1st<< variation seems the best, check with third contract in combo");
        NSUInteger gc1 = [[player.position findRouteTo:contract1.fromNode] count] +   //get from cur pos to grp start
        grouppedCount1 +                                                        //add group's count
        [[contract1.toNode findRouteTo:contract3.fromNode] count] +             //get from group end to third's start
        [[contract3.fromNode findRouteTo:contract3.toNode] count];              //deliver third

        NSUInteger gc2 = [[player.position findRouteTo:contract3.fromNode] count] +  //get from cur pos to third;s start
        [[contract3.fromNode findRouteTo:contract3.toNode] count] +            //start with deliver third
        [[contract3.toNode findRouteTo:contract1.fromNode] count] +            //then get to groupped start
        grouppedCount1;                                                        //add group's count

        //NSLog(@"AI: (possible group 3-combo) after combining with third in combo got counts: %lu %lu - will return smaller of these", (unsigned long)gc1,(unsigned long)gc2);
        if(gc1 < gc2)
        {
            *targets = @[contract2,contract1,contract3];
            return gc1;
        }
        else
        {
            *targets = @[contract3,contract2,contract1];
            return gc2;
        }

    }
    else if(grouppedCount2 < ungrouppedCount && grouppedCount2 < grouppedCount1)
    {
        //NSLog(@"AI: (possible group 3-combo), >>2nd<< variation seems the best, check with third contract in combo");
        NSUInteger gc1 = [[player.position findRouteTo:contract1.fromNode] count] +   //get from cur pos to grp start
        grouppedCount2 +                                                        //add group's count
        [[contract2.toNode findRouteTo:contract3.fromNode] count] +             //get from group end to third's start
        [[contract3.fromNode findRouteTo:contract3.toNode] count];              //deliver third

        NSUInteger gc2 = [[player.position findRouteTo:contract3.fromNode] count] +  //get from cur pos to third;s start
        [[contract3.fromNode findRouteTo:contract3.toNode] count] +            //start with deliver third
        [[contract3.toNode findRouteTo:contract1.fromNode] count] +            //then get to groupped start
        grouppedCount2;                                                        //add group's count

        //NSLog(@"AI: (possible group 3-combo) after combining with third in combo got counts: %lu %lu - will return smaller of these", (unsigned long)gc1,(unsigned long)gc2);
        if(gc1 < gc2)
        {
            *targets = @[contract1,contract2,contract3];
            return gc1;
        }
        else
        {
            *targets = @[contract3,contract1,contract2];
            return gc2;
        }
    }
    else
    {
        //NSLog(@"AI: (possible group 3-combo) no grouped count is better than ungroupped, will return 0");
        return 0;
    }

}

-(NSUInteger)AIGetDistanceForPossibleGroupFromContract1:(SPEContract*)contract1 contract2:(SPEContract*)contract2 targets:(NSArray**)targets forPlayer:(SPEPlayer*)player
{
    //get ungroupped distance:
    NSUInteger c1 = [[contract1.fromNode findRouteTo:contract1.toNode] count];
    NSUInteger c2 = [[contract1.toNode findRouteTo:contract2.fromNode] count];
    NSUInteger c3 = [[contract2.fromNode findRouteTo:contract2.toNode] count];
    NSUInteger ungrouppedCount = c1+c2+c3 -2; /*give some advatage to ungroupped*/
    //NSLog(@"AI: (possible group 2-combo) ungrouped count = %lu", (unsigned long)ungrouppedCount);

    //get groupped count variations:
    NSUInteger grouppedCount1 = [[contract1.fromNode findRouteTo:contract1.toNode via:contract2.toNode] count];
    NSUInteger grouppedCount2 = [[contract1.fromNode findRouteTo:contract2.toNode via:contract1.toNode] count];
    //NSLog(@"AI: (possible group 2-combo) grouped counts = %lu %lu", (unsigned long)grouppedCount1, (unsigned long)grouppedCount2);

    //check if groupped is better:
    if(grouppedCount1 < ungrouppedCount && grouppedCount1 < grouppedCount2)
    {
        //NSLog(@"AI: (possible group 2-combo), >>1st<< variation is the best");
        NSUInteger gc = [[player.position findRouteTo:contract1.fromNode] count] + grouppedCount1;
        *targets = @[contract2,contract1];
        return gc;
    }
    else if(grouppedCount2 < ungrouppedCount && grouppedCount2 < grouppedCount1)
    {
        //NSLog(@"AI: (possible group 2-combo), >>2nd<< variation is the best");
        NSUInteger gc = [[player.position findRouteTo:contract1.fromNode] count] + grouppedCount2;
        *targets = @[contract1,contract2];
        return gc;
    }
    else
    {
        //NSLog(@"AI: (possible group 2-combo) no grouped count is better than ungroupped, will return 0");
        return 0;
    }
    
}

#pragma mark -------- static data ----------

//- (NSDictionary*)getNodesEurope
//{
//    NSDictionary* retNodes;
//
//    NSMutableDictionary *nodesMut = [[NSMutableDictionary alloc] init];
//    NSArray *all = @[
//                     [[SPENode alloc] initRoadWithId:@"11" withXCoord:2241.500000 withYCoord:2379.500000],
//                     [[SPENode alloc] initRoadWithId:@"55" withXCoord:2425.500000 withYCoord:2105.000000],
//                     [[SPENode alloc] initRoadWithId:@"12" withXCoord:1712.500000 withYCoord:1950.000000],
//                     [[SPENode alloc] initCityWithId:@"BEO" withName:R_Belgrade withXCoord:2287.500000 withYCoord:2068.500000],
//                     [[SPENode alloc] initCityWithId:@"HAM" withName:R_Hamburg withXCoord:1565.000000 withYCoord:1144.500000],
//                     [[SPENode alloc] initRoadWithId:@"56" withXCoord:1913.000000 withYCoord:710.000000],
//                     [[SPENode alloc] initCityWithId:@"STO" withName:R_Stockholm withXCoord:2132.500000 withYCoord:484.000000],
//                     [[SPENode alloc] initRoadWithId:@"13" withXCoord:1628.500000 withYCoord:1430.500000],
//                     [[SPENode alloc] initRoadWithId:@"57" withXCoord:941.000000 withYCoord:1545.500000],
//                     [[SPENode alloc] initCityWithId:@"SOF" withName:R_Sofia withXCoord:2485.500000 withYCoord:2280.500000],
//                     [[SPENode alloc] initRoadWithId:@"14" withXCoord:2172.000000 withYCoord:2148.000000],
//                     [[SPENode alloc] initCityWithId:@"ZUR" withName:R_Zurich withXCoord:1461.500000 withYCoord:1777.500000],
//                     [[SPENode alloc] initCityWithId:@"ATH" withName:R_Athens withXCoord:2512.000000 withYCoord:2780.000000],
//                     [[SPENode alloc] initRoadWithId:@"58" withXCoord:1934.000000 withYCoord:1283.500000],
//                     [[SPENode alloc] initRoadWithId:@"15" withXCoord:2557.000000 withYCoord:2109.000000],
//                     [[SPENode alloc] initCityWithId:@"KRA" withName:R_Krakow withXCoord:2220.000000 withYCoord:1510.500000],
//                     [[SPENode alloc] initRoadWithId:@"59" withXCoord:1146.000000 withYCoord:1369.000000],
//                     [[SPENode alloc] initCityWithId:@"WAR" withName:R_Warsaw withXCoord:2302.500000 withYCoord:1294.000000],
//                     [[SPENode alloc] initRoadWithId:@"16" withXCoord:2265.000000 withYCoord:1926.500000],
//                     [[SPENode alloc] initCityWithId:@"ROM" withName:R_Rome withXCoord:1793.500000 withYCoord:2422.500000],
//                     [[SPENode alloc] initCityWithId:@"MIL" withName:R_Milan withXCoord:1547.000000 withYCoord:1985.500000],
//                     [[SPENode alloc] initRoadWithId:@"17" withXCoord:1265.000000 withYCoord:1722.000000],
//                     [[SPENode alloc] initRoadWithId:@"40" withXCoord:1856.500000 withYCoord:2359.000000],
//                     [[SPENode alloc] initCityWithId:@"BER" withName:R_Berlin withXCoord:1792.000000 withYCoord:1230.000000],
//                     [[SPENode alloc] initRoadWithId:@"18" withXCoord:1397.500000 withYCoord:1652.000000],
//                     [[SPENode alloc] initRoadWithId:@"41" withXCoord:1911.500000 withYCoord:2296.000000],
//                     [[SPENode alloc] initCityWithId:@"RIG" withName:R_Riga withXCoord:2526.500000 withYCoord:786.000000],
//                     [[SPENode alloc] initRoadWithId:@"19" withXCoord:1670.000000 withYCoord:1185.500000],
//                     [[SPENode alloc] initRoadWithId:@"42" withXCoord:1457.500000 withYCoord:1279.000000],
//                     [[SPENode alloc] initCityWithId:@"LIS" withName:R_Lisbon withXCoord:273.500000 withYCoord:2709.000000],
//                     [[SPENode alloc] initCityWithId:@"BUC" withName:R_Bucharest withXCoord:2675.500000 withYCoord:2108.500000],
//                     [[SPENode alloc] initRoadWithId:@"43" withXCoord:2558.500000 withYCoord:907.000000],
//                     [[SPENode alloc] initRoadWithId:@"44" withXCoord:2188.500000 withYCoord:1372.500000],
//                     [[SPENode alloc] initCityWithId:@"BOR" withName:R_Bordeaux withXCoord:856.000000 withYCoord:2046.000000],
//                     [[SPENode alloc] initCityWithId:@"BUD" withName:R_Budapest withXCoord:2239.500000 withYCoord:1783.500000],
//                     [[SPENode alloc] initRoadWithId:@"45" withXCoord:1866.500000 withYCoord:1893.500000],
//                     [[SPENode alloc] initRoadWithId:@"46" withXCoord:2069.500000 withYCoord:1511.500000],
//                     [[SPENode alloc] initCityWithId:@"PAR" withName:R_Paris withXCoord:1059.500000 withYCoord:1623.000000],
//                     [[SPENode alloc] initRoadWithId:@"47" withXCoord:1840.000000 withYCoord:471.000000],
//                     [[SPENode alloc] initCityWithId:@"SVQ" withName:R_Seville withXCoord:512.000000 withYCoord:2831.500000],
//                     [[SPENode alloc] initRoadWithId:@"48" withXCoord:2508.000000 withYCoord:2450.500000],
//                     [[SPENode alloc] initCityWithId:@"ZAG" withName:R_Zagreb withXCoord:2012.500000 withYCoord:1965.500000],
//                     [[SPENode alloc] initCityWithId:@"WIE" withName:R_Vienna withXCoord:2002.500000 withYCoord:1688.000000],
//                     [[SPENode alloc] initRoadWithId:@"49" withXCoord:1004.000000 withYCoord:2230.500000],
//                     [[SPENode alloc] initRoadWithId:@"30" withXCoord:1365.000000 withYCoord:1922.000000],
//                     [[SPENode alloc] initCityWithId:@"HEL" withName:R_Helsinki withXCoord:2527.000000 withYCoord:426.000000],
//                     [[SPENode alloc] initRoadWithId:@"31" withXCoord:915.000000 withYCoord:1479.000000],
//                     [[SPENode alloc] initCityWithId:@"SPL" withName:R_Split withXCoord:2013.500000 withYCoord:2180.500000],
//                     [[SPENode alloc] initCityWithId:@"VIL" withName:R_Vilnius withXCoord:2592.500000 withYCoord:1029.500000],
//                     [[SPENode alloc] initCityWithId:@"BIO" withName:R_Bilbao withXCoord:704.500000 withYCoord:2221.000000],
//                     [[SPENode alloc] initRoadWithId:@"32" withXCoord:901.000000 withYCoord:1417.500000],
//                     [[SPENode alloc] initRoadWithId:@"33" withXCoord:1937.500000 withYCoord:1593.000000],
//                     [[SPENode alloc] initRoadWithId:@"34" withXCoord:1577.000000 withYCoord:1591.500000],
//                     [[SPENode alloc] initRoadWithId:@"35" withXCoord:1630.500000 withYCoord:2120.500000],
//                     [[SPENode alloc] initCityWithId:@"MUN" withName:R_Munich withXCoord:1677.500000 withYCoord:1701.000000],
//                     [[SPENode alloc] initRoadWithId:@"36" withXCoord:1193.000000 withYCoord:1843.500000],
//                     [[SPENode alloc] initRoadWithId:@"37" withXCoord:2117.000000 withYCoord:1625.500000],
//                     [[SPENode alloc] initRoadWithId:@"60" withXCoord:1709.000000 withYCoord:2273.000000],
//                     [[SPENode alloc] initRoadWithId:@"61" withXCoord:2574.500000 withYCoord:534.500000],
//                     [[SPENode alloc] initRoadWithId:@"38" withXCoord:2400.500000 withYCoord:433.500000],
//                     [[SPENode alloc] initCityWithId:@"LON" withName:R_London withXCoord:907.000000 withYCoord:1347.500000],
//                     [[SPENode alloc] initCityWithId:@"GOT" withName:R_Gothenburg withXCoord:1699.000000 withYCoord:661.500000],
//                     [[SPENode alloc] initRoadWithId:@"39" withXCoord:1965.000000 withYCoord:2238.000000],
//                     [[SPENode alloc] initRoadWithId:@"62" withXCoord:920.000000 withYCoord:2410.500000],
//                     [[SPENode alloc] initCityWithId:@"PRG" withName:R_Prague withXCoord:1867.500000 withYCoord:1499.500000],
//                     [[SPENode alloc] initRoadWithId:@"63" withXCoord:600.000000 withYCoord:2674.500000],
//                     [[SPENode alloc] initRoadWithId:@"20" withXCoord:1106.000000 withYCoord:2096.500000],
//                     [[SPENode alloc] initRoadWithId:@"64" withXCoord:2584.000000 withYCoord:689.500000],
//                     [[SPENode alloc] initRoadWithId:@"21" withXCoord:935.000000 withYCoord:1827.000000],
//                     [[SPENode alloc] initRoadWithId:@"65" withXCoord:1075.500000 withYCoord:1482.500000],
//                     [[SPENode alloc] initRoadWithId:@"22" withXCoord:1700.500000 withYCoord:546.500000],
//                     [[SPENode alloc] initCityWithId:@"OSL" withName:R_Oslo withXCoord:1633.000000 withYCoord:444.000000],
//                     [[SPENode alloc] initRoadWithId:@"66" withXCoord:532.500000 withYCoord:2259.500000],
//                     [[SPENode alloc] initCityWithId:@"BCN" withName:R_Barcelona withXCoord:1029.500000 withYCoord:2413.500000],
//                     [[SPENode alloc] initRoadWithId:@"23" withXCoord:1309.000000 withYCoord:1431.500000],
//                     [[SPENode alloc] initRoadWithId:@"67" withXCoord:1763.500000 withYCoord:1588.000000],
//                     [[SPENode alloc] initRoadWithId:@"1" withXCoord:399.500000 withYCoord:2334.000000],
//                     [[SPENode alloc] initRoadWithId:@"24" withXCoord:2015.000000 withYCoord:548.000000],
//                     [[SPENode alloc] initCityWithId:@"LYO" withName:R_Lyon withXCoord:1232.000000 withYCoord:1952.500000],
//                     [[SPENode alloc] initRoadWithId:@"2" withXCoord:2445.000000 withYCoord:1162.000000],
//                     [[SPENode alloc] initCityWithId:@"KOB" withName:R_Copenhagen withXCoord:1739.000000 withYCoord:901.000000],
//                     [[SPENode alloc] initRoadWithId:@"3" withXCoord:1747.000000 withYCoord:1396.000000],
//                     [[SPENode alloc] initCityWithId:@"FRA" withName:R_Frankfurt withXCoord:1485.000000 withYCoord:1491.500000],
//                     [[SPENode alloc] initCityWithId:@"AMS" withName:R_Amseterdam withXCoord:1230.500000 withYCoord:1257.000000],
//                     [[SPENode alloc] initRoadWithId:@"4" withXCoord:656.500000 withYCoord:2357.000000],
//                     [[SPENode alloc] initRoadWithId:@"25" withXCoord:844.500000 withYCoord:2233.000000],
//                     [[SPENode alloc] initRoadWithId:@"26" withXCoord:2427.000000 withYCoord:2660.500000],
//                     [[SPENode alloc] initCityWithId:@"POR" withName:R_Porto withXCoord:315.500000 withYCoord:2444.000000],
//                     [[SPENode alloc] initRoadWithId:@"5" withXCoord:778.500000 withYCoord:2424.500000],
//                     [[SPENode alloc] initRoadWithId:@"6" withXCoord:1998.000000 withYCoord:1801.000000],
//                     [[SPENode alloc] initRoadWithId:@"27" withXCoord:296.500000 withYCoord:2585.500000],
//                     [[SPENode alloc] initRoadWithId:@"50" withXCoord:2347.000000 withYCoord:2525.000000],
//                     [[SPENode alloc] initCityWithId:@"MAD" withName:R_Madrid withXCoord:660.000000 withYCoord:2532.000000],
//                     [[SPENode alloc] initRoadWithId:@"7" withXCoord:1557.500000 withYCoord:1742.500000],
//                     [[SPENode alloc] initRoadWithId:@"8" withXCoord:2056.500000 withYCoord:1325.500000],
//                     [[SPENode alloc] initRoadWithId:@"28" withXCoord:1650.500000 withYCoord:1033.000000],
//                     [[SPENode alloc] initRoadWithId:@"51" withXCoord:2274.500000 withYCoord:445.000000],
//                     [[SPENode alloc] initRoadWithId:@"9" withXCoord:1759.000000 withYCoord:787.500000],
//                     [[SPENode alloc] initRoadWithId:@"29" withXCoord:519.500000 withYCoord:2430.000000],
//                     [[SPENode alloc] initRoadWithId:@"52" withXCoord:1122.000000 withYCoord:1728.000000],
//                     [[SPENode alloc] initRoadWithId:@"53" withXCoord:2573.500000 withYCoord:2209.000000],
//                     [[SPENode alloc] initRoadWithId:@"10" withXCoord:378.500000 withYCoord:2773.500000],
//                     [[SPENode alloc] initRoadWithId:@"54" withXCoord:2114.500000 withYCoord:2260.000000],
//                     
//                     [[SPENode alloc] initCityWithId:@"MRS" withName:R_Marseille withXCoord:300 withYCoord:300],
//                     [[SPENode alloc] initRoadWithId:@"80" withXCoord:810 withYCoord:810],
//                     [[SPENode alloc] initRoadWithId:@"81" withXCoord:820 withYCoord:820],
//
//
//                     ];
//
//    for(int c = 0; c < [all count]; c++)
//    {
//        SPENode *n = (SPENode *)all[c];
//
//        if(n.isCity)
//        {
//            n.xCoord +=15;
//            n.yCoord +=15;
//            [nodesMut setObject:n forKey:n.nodeId];
//        }
//        else
//        {
//            n.xCoord +=15;
//            n.yCoord +=15;
//            n.name = [NSString stringWithFormat:@"Road %@", n.name];
//            [nodesMut setObject:n forKey:n.nodeId];
//        }
//    }
//
//    retNodes = [nodesMut copy];
//
//    //define connections ----------------------------------------
//    ((SPENode *) retNodes[@"11"]).adjNodes = @[retNodes[@"50"],retNodes[@"54"]];
//    ((SPENode *) retNodes[@"55"]).adjNodes = @[retNodes[@"BEO"],retNodes[@"15"],retNodes[@"SOF"]];
//    ((SPENode *) retNodes[@"12"]).adjNodes = @[retNodes[@"MIL"],retNodes[@"45"]];
//    ((SPENode *) retNodes[@"BEO"]).adjNodes = @[retNodes[@"16"],retNodes[@"14"],retNodes[@"55"]];
//    ((SPENode *) retNodes[@"HAM"]).adjNodes = @[retNodes[@"28"],retNodes[@"19"],retNodes[@"42"]];
//    ((SPENode *) retNodes[@"56"]).adjNodes = @[retNodes[@"9"],retNodes[@"24"]];
//    ((SPENode *) retNodes[@"STO"]).adjNodes = @[retNodes[@"24"],retNodes[@"51"]];
//    ((SPENode *) retNodes[@"13"]).adjNodes = @[retNodes[@"3"],retNodes[@"FRA"]];
//    ((SPENode *) retNodes[@"57"]).adjNodes = @[retNodes[@"PAR"],retNodes[@"31"],retNodes[@"65"]];
//    ((SPENode *) retNodes[@"SOF"]).adjNodes = @[retNodes[@"55"],retNodes[@"53"],retNodes[@"48"]];
//    ((SPENode *) retNodes[@"14"]).adjNodes = @[retNodes[@"BEO"],retNodes[@"SPL"]];
//    ((SPENode *) retNodes[@"ZUR"]).adjNodes = @[retNodes[@"7"],retNodes[@"18"],retNodes[@"30"]];
//    ((SPENode *) retNodes[@"ATH"]).adjNodes = @[retNodes[@"26"]];
//    ((SPENode *) retNodes[@"58"]).adjNodes = @[retNodes[@"BER"],retNodes[@"8"]];
//    ((SPENode *) retNodes[@"15"]).adjNodes = @[retNodes[@"55"],retNodes[@"BUC"]];
//    ((SPENode *) retNodes[@"KRA"]).adjNodes = @[retNodes[@"44"],retNodes[@"46"],retNodes[@"37"]];
//    ((SPENode *) retNodes[@"59"]).adjNodes = @[retNodes[@"65"],retNodes[@"AMS"],retNodes[@"23"]];
//    ((SPENode *) retNodes[@"WAR"]).adjNodes = @[retNodes[@"2"],retNodes[@"44"]];
//    ((SPENode *) retNodes[@"16"]).adjNodes = @[retNodes[@"BUD"],retNodes[@"BEO"]];
//    ((SPENode *) retNodes[@"ROM"]).adjNodes = @[retNodes[@"60"],retNodes[@"40"]];
//    ((SPENode *) retNodes[@"MIL"]).adjNodes = @[retNodes[@"35"],retNodes[@"12"],retNodes[@"30"]];
//    ((SPENode *) retNodes[@"17"]).adjNodes = @[retNodes[@"18"],retNodes[@"52"]];
//    ((SPENode *) retNodes[@"40"]).adjNodes = @[retNodes[@"ROM"],retNodes[@"41"]];
//    ((SPENode *) retNodes[@"BER"]).adjNodes = @[retNodes[@"58"],retNodes[@"19"],retNodes[@"3"]];
//    ((SPENode *) retNodes[@"18"]).adjNodes = @[retNodes[@"FRA"],retNodes[@"ZUR"],retNodes[@"17"]];
//    ((SPENode *) retNodes[@"41"]).adjNodes = @[retNodes[@"40"],retNodes[@"39"]];
//    ((SPENode *) retNodes[@"RIG"]).adjNodes = @[retNodes[@"64"],retNodes[@"43"]];
//    ((SPENode *) retNodes[@"19"]).adjNodes = @[retNodes[@"BER"],retNodes[@"HAM"]];
//    ((SPENode *) retNodes[@"42"]).adjNodes = @[retNodes[@"FRA"],retNodes[@"HAM"],retNodes[@"AMS"]];
//    ((SPENode *) retNodes[@"LIS"]).adjNodes = @[retNodes[@"27"],retNodes[@"10"]];
//    ((SPENode *) retNodes[@"BUC"]).adjNodes = @[retNodes[@"15"],retNodes[@"53"]];
//    ((SPENode *) retNodes[@"43"]).adjNodes = @[retNodes[@"RIG"],retNodes[@"VIL"]];
//    ((SPENode *) retNodes[@"44"]).adjNodes = @[retNodes[@"WAR"],retNodes[@"KRA"],retNodes[@"8"]];
//    ((SPENode *) retNodes[@"BOR"]).adjNodes = @[retNodes[@"21"],retNodes[@"25"]];
//    ((SPENode *) retNodes[@"BUD"]).adjNodes = @[retNodes[@"37"],retNodes[@"16"]];
//    ((SPENode *) retNodes[@"45"]).adjNodes = @[retNodes[@"6"],retNodes[@"12"],retNodes[@"ZAG"]];
//    ((SPENode *) retNodes[@"46"]).adjNodes = @[retNodes[@"PRG"],retNodes[@"KRA"]];
//    ((SPENode *) retNodes[@"PAR"]).adjNodes = @[retNodes[@"57"],retNodes[@"65"],retNodes[@"52"],retNodes[@"21"]];
//    ((SPENode *) retNodes[@"47"]).adjNodes = @[retNodes[@"22"],retNodes[@"24"]];
//    ((SPENode *) retNodes[@"SVQ"]).adjNodes = @[retNodes[@"10"],retNodes[@"63"]];
//    ((SPENode *) retNodes[@"48"]).adjNodes = @[retNodes[@"SOF"],retNodes[@"26"]];
//    ((SPENode *) retNodes[@"ZAG"]).adjNodes = @[retNodes[@"SPL"],retNodes[@"6"],retNodes[@"45"]];
//    ((SPENode *) retNodes[@"WIE"]).adjNodes = @[retNodes[@"33"],retNodes[@"37"],retNodes[@"6"]];
//    ((SPENode *) retNodes[@"49"]).adjNodes = @[retNodes[@"25"],retNodes[@"20"],retNodes[@"BCN"]];
//    ((SPENode *) retNodes[@"30"]).adjNodes = @[retNodes[@"MIL"],retNodes[@"ZUR"],retNodes[@"LYO"]];
//    ((SPENode *) retNodes[@"HEL"]).adjNodes = @[retNodes[@"38"],retNodes[@"61"]];
//    ((SPENode *) retNodes[@"31"]).adjNodes = @[retNodes[@"57"],retNodes[@"32"]];
//    ((SPENode *) retNodes[@"SPL"]).adjNodes = @[retNodes[@"39"],retNodes[@"14"],retNodes[@"54"],retNodes[@"ZAG"]];
//    ((SPENode *) retNodes[@"VIL"]).adjNodes = @[retNodes[@"43"],retNodes[@"2"]];
//    ((SPENode *) retNodes[@"BIO"]).adjNodes = @[retNodes[@"66"],retNodes[@"25"],retNodes[@"4"]];
//    ((SPENode *) retNodes[@"32"]).adjNodes = @[retNodes[@"31"],retNodes[@"LON"]];
//    ((SPENode *) retNodes[@"33"]).adjNodes = @[retNodes[@"PRG"],retNodes[@"WIE"]];
//    ((SPENode *) retNodes[@"34"]).adjNodes = @[retNodes[@"MUN"],retNodes[@"FRA"]];
//    ((SPENode *) retNodes[@"35"]).adjNodes = @[retNodes[@"60"],retNodes[@"MIL"]];
//    ((SPENode *) retNodes[@"MUN"]).adjNodes = @[retNodes[@"7"],retNodes[@"67"],retNodes[@"34"]];
//    ((SPENode *) retNodes[@"36"]).adjNodes = @[retNodes[@"LYO"],retNodes[@"52"]];
//    ((SPENode *) retNodes[@"37"]).adjNodes = @[retNodes[@"WIE"],retNodes[@"BUD"],retNodes[@"KRA"]];
//    ((SPENode *) retNodes[@"60"]).adjNodes = @[retNodes[@"ROM"],retNodes[@"35"]];
//    ((SPENode *) retNodes[@"61"]).adjNodes = @[retNodes[@"HEL"],retNodes[@"64"]];
//    ((SPENode *) retNodes[@"38"]).adjNodes = @[retNodes[@"51"],retNodes[@"HEL"]];
//    ((SPENode *) retNodes[@"LON"]).adjNodes = @[retNodes[@"32"]];
//    ((SPENode *) retNodes[@"GOT"]).adjNodes = @[retNodes[@"22"],retNodes[@"9"]];
//    ((SPENode *) retNodes[@"39"]).adjNodes = @[retNodes[@"41"],retNodes[@"SPL"]];
//    ((SPENode *) retNodes[@"62"]).adjNodes = @[retNodes[@"5"],retNodes[@"BCN"]];
//    ((SPENode *) retNodes[@"PRG"]).adjNodes = @[retNodes[@"3"],retNodes[@"33"],retNodes[@"67"],retNodes[@"46"]];
//    ((SPENode *) retNodes[@"63"]).adjNodes = @[retNodes[@"MAD"],retNodes[@"SVQ"]];
//    ((SPENode *) retNodes[@"20"]).adjNodes = @[retNodes[@"49"],retNodes[@"LYO"]];
//    ((SPENode *) retNodes[@"64"]).adjNodes = @[retNodes[@"61"],retNodes[@"RIG"]];
//    ((SPENode *) retNodes[@"21"]).adjNodes = @[retNodes[@"PAR"],retNodes[@"BOR"]];
//    ((SPENode *) retNodes[@"65"]).adjNodes = @[retNodes[@"PAR"],retNodes[@"59"],retNodes[@"57"]];
//    ((SPENode *) retNodes[@"22"]).adjNodes = @[retNodes[@"OSL"],retNodes[@"GOT"],retNodes[@"47"]];
//    ((SPENode *) retNodes[@"OSL"]).adjNodes = @[retNodes[@"22"]];
//    ((SPENode *) retNodes[@"66"]).adjNodes = @[retNodes[@"1"],retNodes[@"BIO"]];
//    ((SPENode *) retNodes[@"BCN"]).adjNodes = @[retNodes[@"49"],retNodes[@"62"]];
//    ((SPENode *) retNodes[@"23"]).adjNodes = @[retNodes[@"59"],retNodes[@"FRA"]];
//    ((SPENode *) retNodes[@"67"]).adjNodes = @[retNodes[@"MUN"],retNodes[@"PRG"]];
//    ((SPENode *) retNodes[@"1"]).adjNodes = @[retNodes[@"POR"],retNodes[@"66"],retNodes[@"29"]];
//    ((SPENode *) retNodes[@"24"]).adjNodes = @[retNodes[@"47"],retNodes[@"STO"],retNodes[@"56"]];
//    ((SPENode *) retNodes[@"LYO"]).adjNodes = @[retNodes[@"30"],retNodes[@"36"],retNodes[@"20"]];
//    ((SPENode *) retNodes[@"2"]).adjNodes = @[retNodes[@"WAR"],retNodes[@"VIL"]];
//    ((SPENode *) retNodes[@"KOB"]).adjNodes = @[retNodes[@"9"],retNodes[@"28"]];
//    ((SPENode *) retNodes[@"3"]).adjNodes = @[retNodes[@"PRG"],retNodes[@"BER"],retNodes[@"13"]];
//    ((SPENode *) retNodes[@"FRA"]).adjNodes = @[retNodes[@"34"],retNodes[@"42"],retNodes[@"18"],retNodes[@"13"],retNodes[@"23"]];
//    ((SPENode *) retNodes[@"AMS"]).adjNodes = @[retNodes[@"42"],retNodes[@"59"]];
//    ((SPENode *) retNodes[@"4"]).adjNodes = @[retNodes[@"MAD"],retNodes[@"BIO"]];
//    ((SPENode *) retNodes[@"25"]).adjNodes = @[retNodes[@"BIO"],retNodes[@"BOR"],retNodes[@"49"],retNodes[@"5"]];
//    ((SPENode *) retNodes[@"26"]).adjNodes = @[retNodes[@"48"],retNodes[@"ATH"],retNodes[@"50"]];
//    ((SPENode *) retNodes[@"POR"]).adjNodes = @[retNodes[@"27"],retNodes[@"1"]];
//    ((SPENode *) retNodes[@"5"]).adjNodes = @[retNodes[@"MAD"],retNodes[@"62"],retNodes[@"25"]];
//    ((SPENode *) retNodes[@"6"]).adjNodes = @[retNodes[@"ZAG"],retNodes[@"WIE"],retNodes[@"45"]];
//    ((SPENode *) retNodes[@"27"]).adjNodes = @[retNodes[@"POR"],retNodes[@"LIS"]];
//    ((SPENode *) retNodes[@"50"]).adjNodes = @[retNodes[@"26"],retNodes[@"11"]];
//    ((SPENode *) retNodes[@"MAD"]).adjNodes = @[retNodes[@"63"],retNodes[@"5"],retNodes[@"29"],retNodes[@"4"]];
//    ((SPENode *) retNodes[@"7"]).adjNodes = @[retNodes[@"ZUR"],retNodes[@"MUN"]];
//    ((SPENode *) retNodes[@"8"]).adjNodes = @[retNodes[@"44"],retNodes[@"58"]];
//    ((SPENode *) retNodes[@"28"]).adjNodes = @[retNodes[@"KOB"],retNodes[@"HAM"]];
//    ((SPENode *) retNodes[@"51"]).adjNodes = @[retNodes[@"STO"],retNodes[@"38"]];
//    ((SPENode *) retNodes[@"9"]).adjNodes = @[retNodes[@"KOB"],retNodes[@"GOT"],retNodes[@"56"]];
//    ((SPENode *) retNodes[@"29"]).adjNodes = @[retNodes[@"MAD"],retNodes[@"1"]];
//    ((SPENode *) retNodes[@"52"]).adjNodes = @[retNodes[@"36"],retNodes[@"PAR"],retNodes[@"17"]];
//    ((SPENode *) retNodes[@"53"]).adjNodes = @[retNodes[@"BUC"],retNodes[@"SOF"]];
//    ((SPENode *) retNodes[@"10"]).adjNodes = @[retNodes[@"SVQ"],retNodes[@"LIS"]];
//    ((SPENode *) retNodes[@"54"]).adjNodes = @[retNodes[@"11"],retNodes[@"SPL"]];
//    //end define connections ------------------------------------
//
//    return retNodes;
//}

- (NSDictionary*)getNodesEurope2
{
    NSDictionary* retNodes;

    NSMutableDictionary *nodesMut = [[NSMutableDictionary alloc] init];
    NSArray *all = @[
                    [[SPENode alloc] initRoadWithId:@"11" withXCoord:2245.500000 withYCoord:2383.500000],
                    [[SPENode alloc] initRoadWithId:@"55" withXCoord:2429.500000 withYCoord:2109.000000],
                    [[SPENode alloc] initRoadWithId:@"12" withXCoord:1716.500000 withYCoord:1954.000000],
                    [[SPENode alloc] initCityWithId:@"BEO" withName:R_Belgrade withXCoord:2287.500000 withYCoord:2068.500000],
                    [[SPENode alloc] initCityWithId:@"HAM" withName:R_Hamburg withXCoord:1565.000000 withYCoord:1144.500000],
                    [[SPENode alloc] initRoadWithId:@"56" withXCoord:1917.000000 withYCoord:714.000000],
                    [[SPENode alloc] initCityWithId:@"STO" withName:R_Stockholm withXCoord:2132.500000 withYCoord:484.000000],
                    [[SPENode alloc] initRoadWithId:@"13" withXCoord:1632.500000 withYCoord:1434.500000],
                    [[SPENode alloc] initRoadWithId:@"57" withXCoord:945.000000 withYCoord:1549.500000],
                    [[SPENode alloc] initRoadWithId:@"80" withXCoord:971.500000 withYCoord:1769.500000],
                    [[SPENode alloc] initCityWithId:@"SOF" withName:R_Sofia withXCoord:2485.500000 withYCoord:2280.500000],
                    [[SPENode alloc] initRoadWithId:@"14" withXCoord:2176.000000 withYCoord:2152.000000],
                    [[SPENode alloc] initCityWithId:@"ZUR" withName:R_Zurich withXCoord:1461.500000 withYCoord:1777.500000],
                    [[SPENode alloc] initCityWithId:@"ATH" withName:R_Athens withXCoord:2512.000000 withYCoord:2780.000000],
                    [[SPENode alloc] initRoadWithId:@"58" withXCoord:1938.000000 withYCoord:1287.500000],
                    [[SPENode alloc] initRoadWithId:@"81" withXCoord:1405.500000 withYCoord:2118.000000],
                    [[SPENode alloc] initRoadWithId:@"15" withXCoord:2561.000000 withYCoord:2113.000000],
                    [[SPENode alloc] initCityWithId:@"KRA" withName:R_Krakow withXCoord:2220.000000 withYCoord:1510.500000],
                    [[SPENode alloc] initRoadWithId:@"59" withXCoord:1150.000000 withYCoord:1373.000000],
                    [[SPENode alloc] initCityWithId:@"WAR" withName:R_Warsaw withXCoord:2302.500000 withYCoord:1294.000000],
                    [[SPENode alloc] initRoadWithId:@"16" withXCoord:2269.000000 withYCoord:1930.500000],
                    [[SPENode alloc] initCityWithId:@"ROM" withName:R_Rome withXCoord:1793.500000 withYCoord:2422.500000],
                    [[SPENode alloc] initCityWithId:@"MIL" withName:R_Milan withXCoord:1547.000000 withYCoord:1985.500000],
                    [[SPENode alloc] initRoadWithId:@"17" withXCoord:1269.000000 withYCoord:1726.000000],
                    [[SPENode alloc] initRoadWithId:@"40" withXCoord:1860.500000 withYCoord:2363.000000],
                    [[SPENode alloc] initCityWithId:@"BER" withName:R_Berlin withXCoord:1792.000000 withYCoord:1230.000000],
                    [[SPENode alloc] initRoadWithId:@"18" withXCoord:1401.500000 withYCoord:1656.000000],
                    [[SPENode alloc] initRoadWithId:@"41" withXCoord:1915.500000 withYCoord:2300.000000],
                    [[SPENode alloc] initCityWithId:@"RIG" withName:R_Riga withXCoord:2526.500000 withYCoord:786.000000],
                    [[SPENode alloc] initRoadWithId:@"19" withXCoord:1674.000000 withYCoord:1189.500000],
                    [[SPENode alloc] initRoadWithId:@"42" withXCoord:1461.500000 withYCoord:1283.000000],
                    [[SPENode alloc] initCityWithId:@"LIS" withName:R_Lisbon withXCoord:273.500000 withYCoord:2709.000000],
                    [[SPENode alloc] initCityWithId:@"BUC" withName:R_Bucharest withXCoord:2675.500000 withYCoord:2108.500000],
                    [[SPENode alloc] initRoadWithId:@"43" withXCoord:2562.500000 withYCoord:911.000000],
                    [[SPENode alloc] initRoadWithId:@"44" withXCoord:2192.500000 withYCoord:1376.500000],
                    [[SPENode alloc] initCityWithId:@"BOR" withName:R_Bordeaux withXCoord:856.000000 withYCoord:2046.000000],
                    [[SPENode alloc] initCityWithId:@"BUD" withName:R_Budapest withXCoord:2239.500000 withYCoord:1783.500000],
                    [[SPENode alloc] initRoadWithId:@"45" withXCoord:1870.500000 withYCoord:1897.500000],
                    [[SPENode alloc] initRoadWithId:@"46" withXCoord:2073.500000 withYCoord:1515.500000],
                    [[SPENode alloc] initCityWithId:@"PAR" withName:R_Paris withXCoord:1059.500000 withYCoord:1623.000000],
                    [[SPENode alloc] initRoadWithId:@"47" withXCoord:1844.000000 withYCoord:475.000000],
                    [[SPENode alloc] initCityWithId:@"SVQ" withName:R_Seville withXCoord:512.000000 withYCoord:2831.500000],
                    [[SPENode alloc] initRoadWithId:@"48" withXCoord:2512.000000 withYCoord:2454.500000],
                    [[SPENode alloc] initCityWithId:@"ZAG" withName:R_Zagreb withXCoord:2012.500000 withYCoord:1965.500000],
                    [[SPENode alloc] initCityWithId:@"WIE" withName:R_Vienna withXCoord:2002.500000 withYCoord:1688.000000],
                    [[SPENode alloc] initRoadWithId:@"49" withXCoord:1008.000000 withYCoord:2234.500000],
                    [[SPENode alloc] initRoadWithId:@"30" withXCoord:1369.000000 withYCoord:1926.000000],
                    [[SPENode alloc] initCityWithId:@"HEL" withName:R_Helsinki withXCoord:2527.000000 withYCoord:426.000000],
                    [[SPENode alloc] initRoadWithId:@"31" withXCoord:919.000000 withYCoord:1483.000000],
                    [[SPENode alloc] initCityWithId:@"SPL" withName:R_Split withXCoord:2013.500000 withYCoord:2180.500000],
                    [[SPENode alloc] initCityWithId:@"VIL" withName:R_Vilnius withXCoord:2592.500000 withYCoord:1029.500000],
                    [[SPENode alloc] initCityWithId:@"MRS" withName:R_Marseille withXCoord:1275.000000 withYCoord:2210.500000],
                    [[SPENode alloc] initCityWithId:@"BIO" withName:R_Bilbao withXCoord:704.500000 withYCoord:2221.000000],
                    [[SPENode alloc] initRoadWithId:@"32" withXCoord:905.000000 withYCoord:1421.500000],
                    [[SPENode alloc] initRoadWithId:@"33" withXCoord:1941.500000 withYCoord:1597.000000],
                    [[SPENode alloc] initRoadWithId:@"34" withXCoord:1581.000000 withYCoord:1595.500000],
                    [[SPENode alloc] initRoadWithId:@"35" withXCoord:1634.500000 withYCoord:2124.500000],
                    [[SPENode alloc] initCityWithId:@"MUN" withName:R_Munich withXCoord:1677.500000 withYCoord:1701.000000],
                    [[SPENode alloc] initRoadWithId:@"36" withXCoord:1197.000000 withYCoord:1847.500000],
                    [[SPENode alloc] initRoadWithId:@"37" withXCoord:2121.000000 withYCoord:1629.500000],
                    [[SPENode alloc] initRoadWithId:@"60" withXCoord:1713.000000 withYCoord:2277.000000],
                    [[SPENode alloc] initRoadWithId:@"61" withXCoord:2578.500000 withYCoord:538.500000],
                    [[SPENode alloc] initRoadWithId:@"38" withXCoord:2404.500000 withYCoord:437.500000],
                    [[SPENode alloc] initCityWithId:@"LON" withName:R_London withXCoord:907.000000 withYCoord:1347.500000],
                    [[SPENode alloc] initCityWithId:@"GOT" withName:R_Gothenburg withXCoord:1699.000000 withYCoord:661.500000],
                    [[SPENode alloc] initRoadWithId:@"39" withXCoord:1969.000000 withYCoord:2242.000000],
                    [[SPENode alloc] initRoadWithId:@"62" withXCoord:924.000000 withYCoord:2414.500000],
                    [[SPENode alloc] initCityWithId:@"PRG" withName:R_Prague withXCoord:1867.500000 withYCoord:1499.500000],
                    [[SPENode alloc] initRoadWithId:@"63" withXCoord:604.000000 withYCoord:2678.500000],
                    [[SPENode alloc] initRoadWithId:@"20" withXCoord:1150.000000 withYCoord:2117.000000],
                    [[SPENode alloc] initRoadWithId:@"64" withXCoord:2588.000000 withYCoord:693.500000],
                    [[SPENode alloc] initRoadWithId:@"21" withXCoord:907.000000 withYCoord:1911.500000],
                    [[SPENode alloc] initRoadWithId:@"65" withXCoord:1079.500000 withYCoord:1486.500000],
                    [[SPENode alloc] initRoadWithId:@"22" withXCoord:1704.500000 withYCoord:550.500000],
                    [[SPENode alloc] initCityWithId:@"OSL" withName:R_Oslo withXCoord:1633.000000 withYCoord:444.000000],
                    [[SPENode alloc] initRoadWithId:@"66" withXCoord:536.500000 withYCoord:2263.500000],
                    [[SPENode alloc] initCityWithId:@"BCN" withName:R_Barcelona withXCoord:1029.500000 withYCoord:2413.500000],
                    [[SPENode alloc] initRoadWithId:@"23" withXCoord:1313.000000 withYCoord:1435.500000],
                    [[SPENode alloc] initRoadWithId:@"67" withXCoord:1767.500000 withYCoord:1592.000000],
                    [[SPENode alloc] initRoadWithId:@"1" withXCoord:403.500000 withYCoord:2338.000000],
                    [[SPENode alloc] initRoadWithId:@"24" withXCoord:2019.000000 withYCoord:552.000000],
                    [[SPENode alloc] initCityWithId:@"LYO" withName:R_Lyon withXCoord:1232.000000 withYCoord:1952.500000],
                    [[SPENode alloc] initRoadWithId:@"2" withXCoord:2449.000000 withYCoord:1166.000000],
                    [[SPENode alloc] initCityWithId:@"KOB" withName:R_Copenhagen withXCoord:1739.000000 withYCoord:901.000000],
                    [[SPENode alloc] initRoadWithId:@"3" withXCoord:1751.000000 withYCoord:1400.000000],
                    [[SPENode alloc] initCityWithId:@"FRA" withName:R_Frankfurt withXCoord:1485.000000 withYCoord:1491.500000],
                    [[SPENode alloc] initCityWithId:@"AMS" withName:R_Amseterdam withXCoord:1230.500000 withYCoord:1257.000000],
                    [[SPENode alloc] initRoadWithId:@"4" withXCoord:660.500000 withYCoord:2361.000000],
                    [[SPENode alloc] initRoadWithId:@"25" withXCoord:848.500000 withYCoord:2237.000000],
                    [[SPENode alloc] initRoadWithId:@"26" withXCoord:2431.000000 withYCoord:2664.500000],
                    [[SPENode alloc] initCityWithId:@"POR" withName:R_Porto withXCoord:315.500000 withYCoord:2444.000000],
                    [[SPENode alloc] initRoadWithId:@"5" withXCoord:782.500000 withYCoord:2428.500000],
                    [[SPENode alloc] initRoadWithId:@"6" withXCoord:2002.000000 withYCoord:1805.000000],
                    [[SPENode alloc] initRoadWithId:@"27" withXCoord:300.500000 withYCoord:2589.500000],
                    [[SPENode alloc] initRoadWithId:@"50" withXCoord:2351.000000 withYCoord:2529.000000],
                    [[SPENode alloc] initCityWithId:@"MAD" withName:R_Madrid withXCoord:660.000000 withYCoord:2532.000000],
                    [[SPENode alloc] initRoadWithId:@"7" withXCoord:1561.500000 withYCoord:1746.500000],
                    [[SPENode alloc] initRoadWithId:@"8" withXCoord:2060.500000 withYCoord:1329.500000],
                    [[SPENode alloc] initRoadWithId:@"28" withXCoord:1654.500000 withYCoord:1037.000000],
                    [[SPENode alloc] initRoadWithId:@"51" withXCoord:2278.500000 withYCoord:449.000000],
                    [[SPENode alloc] initRoadWithId:@"9" withXCoord:1763.000000 withYCoord:791.500000],
                    [[SPENode alloc] initRoadWithId:@"29" withXCoord:523.500000 withYCoord:2434.000000],
                    [[SPENode alloc] initRoadWithId:@"52" withXCoord:1126.000000 withYCoord:1732.000000],
                    [[SPENode alloc] initRoadWithId:@"53" withXCoord:2577.500000 withYCoord:2213.000000],
                    [[SPENode alloc] initRoadWithId:@"10" withXCoord:382.500000 withYCoord:2777.500000],
                    [[SPENode alloc] initRoadWithId:@"54" withXCoord:2118.500000 withYCoord:2264.000000]
                     ];

    for(int c = 0; c < [all count]; c++)
    {
        SPENode *n = (SPENode *)all[c];

        if(n.isCity)
        {
            n.xCoord +=15;
            n.yCoord +=15;
            [nodesMut setObject:n forKey:n.nodeId];
        }
        else
        {
            n.xCoord +=15;
            n.yCoord +=15;
            n.name = [NSString stringWithFormat:@"Road %@", n.name];
            [nodesMut setObject:n forKey:n.nodeId];
        }
    }

    retNodes = [nodesMut copy];

    //define connections ----------------------------------------
    ((SPENode *) retNodes[@"11"]).adjNodes = @[retNodes[@"50"],retNodes[@"54"]];
    ((SPENode *) retNodes[@"55"]).adjNodes = @[retNodes[@"BEO"],retNodes[@"15"],retNodes[@"SOF"]];
    ((SPENode *) retNodes[@"12"]).adjNodes = @[retNodes[@"MIL"],retNodes[@"45"]];
    ((SPENode *) retNodes[@"BEO"]).adjNodes = @[retNodes[@"16"],retNodes[@"14"],retNodes[@"55"]];
    ((SPENode *) retNodes[@"HAM"]).adjNodes = @[retNodes[@"28"],retNodes[@"19"],retNodes[@"42"]];
    ((SPENode *) retNodes[@"56"]).adjNodes = @[retNodes[@"9"],retNodes[@"24"]];
    ((SPENode *) retNodes[@"STO"]).adjNodes = @[retNodes[@"24"],retNodes[@"51"]];
    ((SPENode *) retNodes[@"13"]).adjNodes = @[retNodes[@"3"],retNodes[@"FRA"]];
    ((SPENode *) retNodes[@"57"]).adjNodes = @[retNodes[@"PAR"],retNodes[@"31"],retNodes[@"65"]];
    ((SPENode *) retNodes[@"80"]).adjNodes = @[retNodes[@"21"],retNodes[@"PAR"]];
    ((SPENode *) retNodes[@"SOF"]).adjNodes = @[retNodes[@"55"],retNodes[@"53"],retNodes[@"48"]];
    ((SPENode *) retNodes[@"14"]).adjNodes = @[retNodes[@"BEO"],retNodes[@"SPL"]];
    ((SPENode *) retNodes[@"ZUR"]).adjNodes = @[retNodes[@"7"],retNodes[@"18"],retNodes[@"30"]];
    ((SPENode *) retNodes[@"ATH"]).adjNodes = @[retNodes[@"26"]];
    ((SPENode *) retNodes[@"58"]).adjNodes = @[retNodes[@"BER"],retNodes[@"8"]];
    ((SPENode *) retNodes[@"81"]).adjNodes = @[retNodes[@"MRS"],retNodes[@"MIL"]];
    ((SPENode *) retNodes[@"15"]).adjNodes = @[retNodes[@"55"],retNodes[@"BUC"]];
    ((SPENode *) retNodes[@"KRA"]).adjNodes = @[retNodes[@"44"],retNodes[@"46"],retNodes[@"37"]];
    ((SPENode *) retNodes[@"59"]).adjNodes = @[retNodes[@"65"],retNodes[@"AMS"],retNodes[@"23"]];
    ((SPENode *) retNodes[@"WAR"]).adjNodes = @[retNodes[@"2"],retNodes[@"44"]];
    ((SPENode *) retNodes[@"16"]).adjNodes = @[retNodes[@"BUD"],retNodes[@"BEO"]];
    ((SPENode *) retNodes[@"ROM"]).adjNodes = @[retNodes[@"60"],retNodes[@"40"]];
    ((SPENode *) retNodes[@"MIL"]).adjNodes = @[retNodes[@"35"],retNodes[@"12"],retNodes[@"30"],retNodes[@"81"]];
    ((SPENode *) retNodes[@"17"]).adjNodes = @[retNodes[@"18"],retNodes[@"52"]];
    ((SPENode *) retNodes[@"40"]).adjNodes = @[retNodes[@"ROM"],retNodes[@"41"]];
    ((SPENode *) retNodes[@"BER"]).adjNodes = @[retNodes[@"58"],retNodes[@"19"],retNodes[@"3"]];
    ((SPENode *) retNodes[@"18"]).adjNodes = @[retNodes[@"FRA"],retNodes[@"ZUR"],retNodes[@"17"]];
    ((SPENode *) retNodes[@"41"]).adjNodes = @[retNodes[@"40"],retNodes[@"39"]];
    ((SPENode *) retNodes[@"RIG"]).adjNodes = @[retNodes[@"64"],retNodes[@"43"]];
    ((SPENode *) retNodes[@"19"]).adjNodes = @[retNodes[@"BER"],retNodes[@"HAM"]];
    ((SPENode *) retNodes[@"42"]).adjNodes = @[retNodes[@"FRA"],retNodes[@"HAM"],retNodes[@"AMS"]];
    ((SPENode *) retNodes[@"LIS"]).adjNodes = @[retNodes[@"27"],retNodes[@"10"]];
    ((SPENode *) retNodes[@"BUC"]).adjNodes = @[retNodes[@"15"],retNodes[@"53"]];
    ((SPENode *) retNodes[@"43"]).adjNodes = @[retNodes[@"RIG"],retNodes[@"VIL"]];
    ((SPENode *) retNodes[@"44"]).adjNodes = @[retNodes[@"WAR"],retNodes[@"KRA"],retNodes[@"8"]];
    ((SPENode *) retNodes[@"BOR"]).adjNodes = @[retNodes[@"21"],retNodes[@"25"]];
    ((SPENode *) retNodes[@"BUD"]).adjNodes = @[retNodes[@"37"],retNodes[@"16"]];
    ((SPENode *) retNodes[@"45"]).adjNodes = @[retNodes[@"6"],retNodes[@"12"],retNodes[@"ZAG"]];
    ((SPENode *) retNodes[@"46"]).adjNodes = @[retNodes[@"PRG"],retNodes[@"KRA"]];
    ((SPENode *) retNodes[@"PAR"]).adjNodes = @[retNodes[@"57"],retNodes[@"65"],retNodes[@"52"],retNodes[@"80"]];
    ((SPENode *) retNodes[@"47"]).adjNodes = @[retNodes[@"22"],retNodes[@"24"]];
    ((SPENode *) retNodes[@"SVQ"]).adjNodes = @[retNodes[@"10"],retNodes[@"63"]];
    ((SPENode *) retNodes[@"48"]).adjNodes = @[retNodes[@"SOF"],retNodes[@"26"]];
    ((SPENode *) retNodes[@"ZAG"]).adjNodes = @[retNodes[@"SPL"],retNodes[@"6"],retNodes[@"45"]];
    ((SPENode *) retNodes[@"WIE"]).adjNodes = @[retNodes[@"33"],retNodes[@"37"],retNodes[@"6"]];
    ((SPENode *) retNodes[@"49"]).adjNodes = @[retNodes[@"25"],retNodes[@"20"],retNodes[@"BCN"]];
    ((SPENode *) retNodes[@"30"]).adjNodes = @[retNodes[@"MIL"],retNodes[@"ZUR"],retNodes[@"LYO"]];
    ((SPENode *) retNodes[@"HEL"]).adjNodes = @[retNodes[@"38"],retNodes[@"61"]];
    ((SPENode *) retNodes[@"31"]).adjNodes = @[retNodes[@"57"],retNodes[@"32"]];
    ((SPENode *) retNodes[@"SPL"]).adjNodes = @[retNodes[@"39"],retNodes[@"14"],retNodes[@"54"],retNodes[@"ZAG"]];
    ((SPENode *) retNodes[@"VIL"]).adjNodes = @[retNodes[@"43"],retNodes[@"2"]];
    ((SPENode *) retNodes[@"MRS"]).adjNodes = @[retNodes[@"20"],retNodes[@"81"]];
    ((SPENode *) retNodes[@"BIO"]).adjNodes = @[retNodes[@"66"],retNodes[@"25"],retNodes[@"4"]];
    ((SPENode *) retNodes[@"32"]).adjNodes = @[retNodes[@"31"],retNodes[@"LON"]];
    ((SPENode *) retNodes[@"33"]).adjNodes = @[retNodes[@"PRG"],retNodes[@"WIE"]];
    ((SPENode *) retNodes[@"34"]).adjNodes = @[retNodes[@"MUN"],retNodes[@"FRA"]];
    ((SPENode *) retNodes[@"35"]).adjNodes = @[retNodes[@"60"],retNodes[@"MIL"]];
    ((SPENode *) retNodes[@"MUN"]).adjNodes = @[retNodes[@"7"],retNodes[@"67"],retNodes[@"34"]];
    ((SPENode *) retNodes[@"36"]).adjNodes = @[retNodes[@"LYO"],retNodes[@"52"]];
    ((SPENode *) retNodes[@"37"]).adjNodes = @[retNodes[@"WIE"],retNodes[@"BUD"],retNodes[@"KRA"]];
    ((SPENode *) retNodes[@"60"]).adjNodes = @[retNodes[@"ROM"],retNodes[@"35"]];
    ((SPENode *) retNodes[@"61"]).adjNodes = @[retNodes[@"HEL"],retNodes[@"64"]];
    ((SPENode *) retNodes[@"38"]).adjNodes = @[retNodes[@"51"],retNodes[@"HEL"]];
    ((SPENode *) retNodes[@"LON"]).adjNodes = @[retNodes[@"32"]];
    ((SPENode *) retNodes[@"GOT"]).adjNodes = @[retNodes[@"22"],retNodes[@"9"]];
    ((SPENode *) retNodes[@"39"]).adjNodes = @[retNodes[@"41"],retNodes[@"SPL"]];
    ((SPENode *) retNodes[@"62"]).adjNodes = @[retNodes[@"5"],retNodes[@"BCN"]];
    ((SPENode *) retNodes[@"PRG"]).adjNodes = @[retNodes[@"3"],retNodes[@"33"],retNodes[@"67"],retNodes[@"46"]];
    ((SPENode *) retNodes[@"63"]).adjNodes = @[retNodes[@"MAD"],retNodes[@"SVQ"]];
    ((SPENode *) retNodes[@"20"]).adjNodes = @[retNodes[@"49"],retNodes[@"LYO"],retNodes[@"MRS"]];
    ((SPENode *) retNodes[@"64"]).adjNodes = @[retNodes[@"61"],retNodes[@"RIG"]];
    ((SPENode *) retNodes[@"21"]).adjNodes = @[retNodes[@"BOR"],retNodes[@"80"]];
    ((SPENode *) retNodes[@"65"]).adjNodes = @[retNodes[@"PAR"],retNodes[@"59"],retNodes[@"57"]];
    ((SPENode *) retNodes[@"22"]).adjNodes = @[retNodes[@"OSL"],retNodes[@"GOT"],retNodes[@"47"]];
    ((SPENode *) retNodes[@"OSL"]).adjNodes = @[retNodes[@"22"]];
    ((SPENode *) retNodes[@"66"]).adjNodes = @[retNodes[@"1"],retNodes[@"BIO"]];
    ((SPENode *) retNodes[@"BCN"]).adjNodes = @[retNodes[@"49"],retNodes[@"62"]];
    ((SPENode *) retNodes[@"23"]).adjNodes = @[retNodes[@"59"],retNodes[@"FRA"]];
    ((SPENode *) retNodes[@"67"]).adjNodes = @[retNodes[@"MUN"],retNodes[@"PRG"]];
    ((SPENode *) retNodes[@"1"]).adjNodes = @[retNodes[@"POR"],retNodes[@"66"],retNodes[@"29"]];
    ((SPENode *) retNodes[@"24"]).adjNodes = @[retNodes[@"47"],retNodes[@"STO"],retNodes[@"56"]];
    ((SPENode *) retNodes[@"LYO"]).adjNodes = @[retNodes[@"30"],retNodes[@"36"],retNodes[@"20"]];
    ((SPENode *) retNodes[@"2"]).adjNodes = @[retNodes[@"WAR"],retNodes[@"VIL"]];
    ((SPENode *) retNodes[@"KOB"]).adjNodes = @[retNodes[@"9"],retNodes[@"28"]];
    ((SPENode *) retNodes[@"3"]).adjNodes = @[retNodes[@"PRG"],retNodes[@"BER"],retNodes[@"13"]];
    ((SPENode *) retNodes[@"FRA"]).adjNodes = @[retNodes[@"34"],retNodes[@"42"],retNodes[@"18"],retNodes[@"13"],retNodes[@"23"]];
    ((SPENode *) retNodes[@"AMS"]).adjNodes = @[retNodes[@"42"],retNodes[@"59"]];
    ((SPENode *) retNodes[@"4"]).adjNodes = @[retNodes[@"MAD"],retNodes[@"BIO"]];
    ((SPENode *) retNodes[@"25"]).adjNodes = @[retNodes[@"BIO"],retNodes[@"BOR"],retNodes[@"49"],retNodes[@"5"]];
    ((SPENode *) retNodes[@"26"]).adjNodes = @[retNodes[@"48"],retNodes[@"ATH"],retNodes[@"50"]];
    ((SPENode *) retNodes[@"POR"]).adjNodes = @[retNodes[@"27"],retNodes[@"1"]];
    ((SPENode *) retNodes[@"5"]).adjNodes = @[retNodes[@"MAD"],retNodes[@"62"],retNodes[@"25"]];
    ((SPENode *) retNodes[@"6"]).adjNodes = @[retNodes[@"ZAG"],retNodes[@"WIE"],retNodes[@"45"]];
    ((SPENode *) retNodes[@"27"]).adjNodes = @[retNodes[@"POR"],retNodes[@"LIS"]];
    ((SPENode *) retNodes[@"50"]).adjNodes = @[retNodes[@"26"],retNodes[@"11"]];
    ((SPENode *) retNodes[@"MAD"]).adjNodes = @[retNodes[@"63"],retNodes[@"5"],retNodes[@"29"],retNodes[@"4"]];
    ((SPENode *) retNodes[@"7"]).adjNodes = @[retNodes[@"ZUR"],retNodes[@"MUN"]];
    ((SPENode *) retNodes[@"8"]).adjNodes = @[retNodes[@"44"],retNodes[@"58"]];
    ((SPENode *) retNodes[@"28"]).adjNodes = @[retNodes[@"KOB"],retNodes[@"HAM"]];
    ((SPENode *) retNodes[@"51"]).adjNodes = @[retNodes[@"STO"],retNodes[@"38"]];
    ((SPENode *) retNodes[@"9"]).adjNodes = @[retNodes[@"KOB"],retNodes[@"GOT"],retNodes[@"56"]];
    ((SPENode *) retNodes[@"29"]).adjNodes = @[retNodes[@"MAD"],retNodes[@"1"]];
    ((SPENode *) retNodes[@"52"]).adjNodes = @[retNodes[@"36"],retNodes[@"PAR"],retNodes[@"17"]];
    ((SPENode *) retNodes[@"53"]).adjNodes = @[retNodes[@"BUC"],retNodes[@"SOF"]];
    ((SPENode *) retNodes[@"10"]).adjNodes = @[retNodes[@"SVQ"],retNodes[@"LIS"]];
    ((SPENode *) retNodes[@"54"]).adjNodes = @[retNodes[@"11"],retNodes[@"SPL"]];
    //end define connections ------------------------------------
    
    return retNodes;
}


- (NSDictionary*)getNodesUSAEast
{
    NSDictionary* retNodes;

    NSMutableDictionary *nodesMut = [[NSMutableDictionary alloc] init];
    NSArray *all = @[

                     [[SPENode alloc] initRoadWithId:@"1040" withXCoord:1567.000000 withYCoord:1087.000000],
                     [[SPENode alloc] initRoadWithId:@"1026" withXCoord:303.000000 withYCoord:1867.500000],
                     [[SPENode alloc] initRoadWithId:@"1019" withXCoord:1824.500000 withYCoord:2246.000000],
                     [[SPENode alloc] initRoadWithId:@"1033" withXCoord:1140.500000 withYCoord:1253.500000],
                     [[SPENode alloc] initCityWithId:@"LOU" withName:@"Louisville" withXCoord:1435.000000 withYCoord:1411.000000],
                     [[SPENode alloc] initRoadWithId:@"1005" withXCoord:1669.000000 withYCoord:823.000000],
                     [[SPENode alloc] initRoadWithId:@"1048" withXCoord:2779.500000 withYCoord:387.500000],
                     [[SPENode alloc] initCityWithId:@"ORL" withName:@"New Orleans" withXCoord:973.000000 withYCoord:2692.500000],
                     [[SPENode alloc] initCityWithId:@"OMA" withName:@"Omaha" withXCoord:273.500000 withYCoord:888.500000],
                     [[SPENode alloc] initRoadWithId:@"1012" withXCoord:1268.500000 withYCoord:2211.500000],
                     [[SPENode alloc] initCityWithId:@"AUS" withName:@"Austin" withXCoord:59.000000 withYCoord:2711.000000],
                     [[SPENode alloc] initCityWithId:@"NYC" withName:@"New York" withXCoord:2772.000000 withYCoord:984.500000],
                     [[SPENode alloc] initRoadWithId:@"1041" withXCoord:1197.500000 withYCoord:2533.500000],
                     [[SPENode alloc] initRoadWithId:@"1034" withXCoord:243.000000 withYCoord:2484.000000],
                     [[SPENode alloc] initRoadWithId:@"1027" withXCoord:2557.500000 withYCoord:884.000000],
                     [[SPENode alloc] initCityWithId:@"NAS" withName:@"Nashville" withXCoord:1317.000000 withYCoord:1765.500000],
                     [[SPENode alloc] initCityWithId:@"MON" withName:@"Montreal" withXCoord:2823.000000 withYCoord:103.000000],
                     [[SPENode alloc] initCityWithId:@"DSM" withName:@"Des Moines" withXCoord:542.000000 withYCoord:831.000000],
                     [[SPENode alloc] initRoadWithId:@"1013" withXCoord:167.500000 withYCoord:2830.500000],
                     [[SPENode alloc] initRoadWithId:@"1049" withXCoord:693.000000 withYCoord:2391.500000],
                     [[SPENode alloc] initRoadWithId:@"1006" withXCoord:918.000000 withYCoord:2539.500000],
                     [[SPENode alloc] initCityWithId:@"PHI" withName:@"Philadelphia" withXCoord:2638.000000 withYCoord:1118.000000],
                     [[SPENode alloc] initRoadWithId:@"1020" withXCoord:1011.000000 withYCoord:776.500000],
                     [[SPENode alloc] initRoadWithId:@"1035" withXCoord:991.500000 withYCoord:1523.500000],
                     [[SPENode alloc] initRoadWithId:@"1028" withXCoord:2296.000000 withYCoord:1569.500000],
                     [[SPENode alloc] initRoadWithId:@"1042" withXCoord:815.000000 withYCoord:785.000000],
                     [[SPENode alloc] initCityWithId:@"DAL" withName:@"Dallas" withXCoord:179.000000 withYCoord:2312.500000],
                     [[SPENode alloc] initRoadWithId:@"1014" withXCoord:516.000000 withYCoord:1892.500000],
                     //[[SPENode alloc] initRoadWithId:@"1007" withXCoord:823.000000 withYCoord:1067.000000],
                     [[SPENode alloc] initRoadWithId:@"1021" withXCoord:116.500000 withYCoord:2509.000000],
                     [[SPENode alloc] initCityWithId:@"CHA" withName:@"Charlotte" withXCoord:1990.000000 withYCoord:1913.500000],
                     [[SPENode alloc] initCityWithId:@"JAX" withName:@"Jacksonville" withXCoord:1904.500000 withYCoord:2692.000000],
                     [[SPENode alloc] initCityWithId:@"MGM" withName:@"Montgomery" withXCoord:1377.000000 withYCoord:2383.000000],
                     [[SPENode alloc] initRoadWithId:@"1036" withXCoord:739.500000 withYCoord:2663.500000],
                     [[SPENode alloc] initRoadWithId:@"1029" withXCoord:1457.000000 withYCoord:836.500000],
                     [[SPENode alloc] initCityWithId:@"ATL" withName:@"Atlanta" withXCoord:1591.500000 withYCoord:2155.000000],
                     [[SPENode alloc] initRoadWithId:@"1050" withXCoord:262.000000 withYCoord:1364.000000],
                     [[SPENode alloc] initRoadWithId:@"1043" withXCoord:1484.500000 withYCoord:2252.500000],
                     [[SPENode alloc] initCityWithId:@"OKL" withName:@"Oklahoma City" withXCoord:91.500000 withYCoord:1878.000000],
                     [[SPENode alloc] initCityWithId:@"HOU" withName:@"Houston" withXCoord:337.500000 withYCoord:2776.000000],
                     [[SPENode alloc] initRoadWithId:@"1015" withXCoord:467.000000 withYCoord:2375.500000],
                     [[SPENode alloc] initCityWithId:@"JAC" withName:@"Jackson" withXCoord:927.500000 withYCoord:2392.500000],
                     [[SPENode alloc] initRoadWithId:@"1008" withXCoord:974.000000 withYCoord:1730.500000],
                     [[SPENode alloc] initCityWithId:@"CLE" withName:@"Cleveland" withXCoord:1896.000000 withYCoord:846.000000],
                     [[SPENode alloc] initCityWithId:@"TLH" withName:@"Tallahassee" withXCoord:1632.500000 withYCoord:2619.500000],
                     [[SPENode alloc] initCityWithId:@"CIN" withName:@"Cincinnati" withXCoord:1574.000000 withYCoord:1264.000000],
                     [[SPENode alloc] initCityWithId:@"LIT" withName:@"Little Rock" withXCoord:693.500000 withYCoord:2002.500000],
                     [[SPENode alloc] initRoadWithId:@"1022" withXCoord:699.500000 withYCoord:1321.000000],
                     [[SPENode alloc] initRoadWithId:@"1001" withXCoord:2397.000000 withYCoord:737.500000],
                     [[SPENode alloc] initRoadWithId:@"1037" withXCoord:2130.500000 withYCoord:1735.000000],
                     [[SPENode alloc] initRoadWithId:@"1044" withXCoord:1322.500000 withYCoord:975.000000],
                     [[SPENode alloc] initCityWithId:@"OTA" withName:@"Ottawa" withXCoord:2578.000000 withYCoord:122.500000],
                     [[SPENode alloc] initRoadWithId:@"1030" withXCoord:1064.500000 withYCoord:2199.500000],
                     [[SPENode alloc] initRoadWithId:@"1023" withXCoord:329.500000 withYCoord:1087.500000],
                     [[SPENode alloc] initRoadWithId:@"1016" withXCoord:2076.500000 withYCoord:731.500000],
                     [[SPENode alloc] initCityWithId:@"COL" withName:@"Columbus" withXCoord:1750.500000 withYCoord:1116.500000],
                     [[SPENode alloc] initRoadWithId:@"1009" withXCoord:1127.500000 withYCoord:1837.000000],
                     [[SPENode alloc] initRoadWithId:@"1002" withXCoord:517.500000 withYCoord:2666.500000],
                     [[SPENode alloc] initCityWithId:@"IND" withName:@"Indianapolis" withXCoord:1391.500000 withYCoord:1147.000000],
                     [[SPENode alloc] initRoadWithId:@"1038" withXCoord:540.500000 withYCoord:2129.000000],
                     [[SPENode alloc] initRoadWithId:@"1045" withXCoord:96.000000 withYCoord:1699.500000],
                     [[SPENode alloc] initCityWithId:@"DET" withName:@"Detroit" withXCoord:1746.500000 withYCoord:696.500000],
                     [[SPENode alloc] initCityWithId:@"MKE" withName:@"Milwaukee" withXCoord:1188.000000 withYCoord:563.000000],
                     [[SPENode alloc] initRoadWithId:@"1017" withXCoord:2754.500000 withYCoord:661.500000],
                     [[SPENode alloc] initCityWithId:@"NOR" withName:@"Norfolk" withXCoord:2511.000000 withYCoord:1586.500000],
                     //[[SPENode alloc] initRoadWithId:@"1024" withXCoord:963.500000 withYCoord:1049.500000],
                     [[SPENode alloc] initRoadWithId:@"1031" withXCoord:1796.000000 withYCoord:2031.000000],
                     [[SPENode alloc] initRoadWithId:@"1003" withXCoord:117.500000 withYCoord:1508.500000],
                     [[SPENode alloc] initRoadWithId:@"1046" withXCoord:1385.500000 withYCoord:1576.000000],
                     //[[SPENode alloc] initRoadWithId:@"1039" withXCoord:895.000000 withYCoord:1055.500000],
                     [[SPENode alloc] initRoadWithId:@"1010" withXCoord:373.000000 withYCoord:2230.500000],
                     [[SPENode alloc] initCityWithId:@"BUF" withName:@"Buffalo" withXCoord:2232.500000 withYCoord:576.000000],
                     [[SPENode alloc] initRoadWithId:@"1025" withXCoord:1428.000000 withYCoord:2570.000000],
                     [[SPENode alloc] initRoadWithId:@"1018" withXCoord:2357.000000 withYCoord:271.500000],
                     [[SPENode alloc] initRoadWithId:@"1032" withXCoord:298.500000 withYCoord:2640.500000],
                     [[SPENode alloc] initCityWithId:@"KAN" withName:@"Kansas City" withXCoord:429.000000 withYCoord:1266.500000],
                     [[SPENode alloc] initCityWithId:@"WAS" withName:@"Washington" withXCoord:2422.500000 withYCoord:1294.500000],
                     [[SPENode alloc] initCityWithId:@"TOR" withName:@"Toronto" withXCoord:2157.000000 withYCoord:448.500000],
                     [[SPENode alloc] initCityWithId:@"STL" withName:@"St. Louis" withXCoord:933.000000 withYCoord:1352.000000],
                     [[SPENode alloc] initCityWithId:@"CHI" withName:@"Chicago" withXCoord:1223.000000 withYCoord:778.000000],
                     [[SPENode alloc] initRoadWithId:@"1011" withXCoord:1227.500000 withYCoord:2020.000000],
                     //[[SPENode alloc] initRoadWithId:@"1047" withXCoord:1026.500000 withYCoord:1052.500000],
                     [[SPENode alloc] initRoadWithId:@"1004" withXCoord:1857.500000 withYCoord:2457.500000],
                     [[SPENode alloc] initCityWithId:@"MEM" withName:@"Memphis" withXCoord:946.000000 withYCoord:1931.000000]

                     ];

    for(int c = 0; c < [all count]; c++)
    {
        SPENode *n = (SPENode *)all[c];

        if(n.isCity)
        {
            n.xCoord +=15;
            n.yCoord +=15;
            [nodesMut setObject:n forKey:n.nodeId];
        }
        else
        {
            n.xCoord +=15;
            n.yCoord +=15;
            n.name = [NSString stringWithFormat:@"Road %@", n.name];
            [nodesMut setObject:n forKey:n.nodeId];
        }
    }

    retNodes = [nodesMut copy];

    //define connections ----------------------------------------


    ((SPENode *) retNodes[@"1040"]).adjNodes = @[retNodes[@"IND"],retNodes[@"COL"]];
    ((SPENode *) retNodes[@"1026"]).adjNodes = @[retNodes[@"1014"],retNodes[@"OKL"]];
    ((SPENode *) retNodes[@"1019"]).adjNodes = @[retNodes[@"1004"],retNodes[@"1031"]];
    ((SPENode *) retNodes[@"1033"]).adjNodes = @[retNodes[@"STL"],retNodes[@"IND"]];
    ((SPENode *) retNodes[@"LOU"]).adjNodes = @[retNodes[@"1046"],retNodes[@"CIN"]];
    ((SPENode *) retNodes[@"1005"]).adjNodes = @[retNodes[@"CLE"],retNodes[@"DET"],retNodes[@"1029"]];
    ((SPENode *) retNodes[@"1048"]).adjNodes = @[retNodes[@"1017"],retNodes[@"MON"]];
    ((SPENode *) retNodes[@"ORL"]).adjNodes = @[retNodes[@"1041"],retNodes[@"1006"],retNodes[@"1036"]];
    ((SPENode *) retNodes[@"OMA"]).adjNodes = @[retNodes[@"DSM"],retNodes[@"1023"]];
    ((SPENode *) retNodes[@"1012"]).adjNodes = @[retNodes[@"1030"],retNodes[@"MGM"],retNodes[@"1011"]];
    ((SPENode *) retNodes[@"AUS"]).adjNodes = @[retNodes[@"1021"],retNodes[@"1013"]];
    ((SPENode *) retNodes[@"NYC"]).adjNodes = @[retNodes[@"1027"],retNodes[@"PHI"],retNodes[@"1017"]];
    ((SPENode *) retNodes[@"1041"]).adjNodes = @[retNodes[@"MGM"],retNodes[@"ORL"],retNodes[@"1025"]];
    ((SPENode *) retNodes[@"1034"]).adjNodes = @[retNodes[@"DAL"],retNodes[@"1032"]];
    ((SPENode *) retNodes[@"1027"]).adjNodes = @[retNodes[@"NYC"],retNodes[@"1001"]];
    ((SPENode *) retNodes[@"NAS"]).adjNodes = @[retNodes[@"1009"],retNodes[@"1046"],retNodes[@"1011"]];
    ((SPENode *) retNodes[@"MON"]).adjNodes = @[retNodes[@"OTA"],retNodes[@"1048"]];
    ((SPENode *) retNodes[@"DSM"]).adjNodes = @[retNodes[@"1042"],retNodes[@"OMA"]];
    ((SPENode *) retNodes[@"1013"]).adjNodes = @[retNodes[@"AUS"],retNodes[@"HOU"]];
    ((SPENode *) retNodes[@"1049"]).adjNodes = @[retNodes[@"1015"],retNodes[@"JAC"]];
    ((SPENode *) retNodes[@"1006"]).adjNodes = @[retNodes[@"ORL"],retNodes[@"JAC"]];
    ((SPENode *) retNodes[@"PHI"]).adjNodes = @[retNodes[@"NYC"],retNodes[@"WAS"]];
    ((SPENode *) retNodes[@"1020"]).adjNodes = @[retNodes[@"1042"],retNodes[@"CHI"],retNodes[@"MKE"]];
    ((SPENode *) retNodes[@"1035"]).adjNodes = @[retNodes[@"1008"],retNodes[@"STL"]];
    ((SPENode *) retNodes[@"1028"]).adjNodes = @[retNodes[@"NOR"],retNodes[@"1037"]];
    ((SPENode *) retNodes[@"1042"]).adjNodes = @[retNodes[@"DSM"],retNodes[@"1020"]];
    ((SPENode *) retNodes[@"DAL"]).adjNodes = @[retNodes[@"1010"],retNodes[@"1015"],retNodes[@"1021"],retNodes[@"1034"]];
    ((SPENode *) retNodes[@"1014"]).adjNodes = @[retNodes[@"LIT"],retNodes[@"1026"]];
    ((SPENode *) retNodes[@"1021"]).adjNodes = @[retNodes[@"DAL"],retNodes[@"AUS"]];
    ((SPENode *) retNodes[@"CHA"]).adjNodes = @[retNodes[@"1037"],retNodes[@"1031"]];
    ((SPENode *) retNodes[@"JAX"]).adjNodes = @[retNodes[@"TLH"],retNodes[@"1004"]];
    ((SPENode *) retNodes[@"MGM"]).adjNodes = @[retNodes[@"1043"],retNodes[@"1041"],retNodes[@"1012"]];
    ((SPENode *) retNodes[@"1036"]).adjNodes = @[retNodes[@"1002"],retNodes[@"ORL"]];
    ((SPENode *) retNodes[@"1029"]).adjNodes = @[retNodes[@"CHI"],retNodes[@"1005"]];
    ((SPENode *) retNodes[@"ATL"]).adjNodes = @[retNodes[@"1031"],retNodes[@"1043"]];
    ((SPENode *) retNodes[@"1050"]).adjNodes = @[retNodes[@"1003"],retNodes[@"KAN"]];
    ((SPENode *) retNodes[@"1043"]).adjNodes = @[retNodes[@"ATL"],retNodes[@"MGM"]];
    ((SPENode *) retNodes[@"OKL"]).adjNodes = @[retNodes[@"1026"],retNodes[@"1045"]];
    ((SPENode *) retNodes[@"HOU"]).adjNodes = @[retNodes[@"1013"],retNodes[@"1002"],retNodes[@"1032"]];
    ((SPENode *) retNodes[@"1015"]).adjNodes = @[retNodes[@"DAL"],retNodes[@"1049"]];
    ((SPENode *) retNodes[@"JAC"]).adjNodes = @[retNodes[@"1049"],retNodes[@"1006"],retNodes[@"1030"]];
    ((SPENode *) retNodes[@"1008"]).adjNodes = @[retNodes[@"MEM"],retNodes[@"1035"]];
    ((SPENode *) retNodes[@"CLE"]).adjNodes = @[retNodes[@"COL"],retNodes[@"1005"],retNodes[@"1016"]];
    ((SPENode *) retNodes[@"TLH"]).adjNodes = @[retNodes[@"1025"],retNodes[@"JAX"]];
    ((SPENode *) retNodes[@"CIN"]).adjNodes = @[retNodes[@"LOU"],retNodes[@"COL"]];
    ((SPENode *) retNodes[@"LIT"]).adjNodes = @[retNodes[@"MEM"],retNodes[@"1014"],retNodes[@"1038"]];
    ((SPENode *) retNodes[@"1022"]).adjNodes = @[retNodes[@"KAN"],retNodes[@"STL"]];
    ((SPENode *) retNodes[@"1001"]).adjNodes = @[retNodes[@"1027"],retNodes[@"BUF"]];
    ((SPENode *) retNodes[@"1037"]).adjNodes = @[retNodes[@"1028"],retNodes[@"CHA"]];
    ((SPENode *) retNodes[@"1044"]).adjNodes = @[retNodes[@"IND"],retNodes[@"CHI"]];
    ((SPENode *) retNodes[@"OTA"]).adjNodes = @[retNodes[@"1018"],retNodes[@"MON"]];
    ((SPENode *) retNodes[@"1030"]).adjNodes = @[retNodes[@"JAC"],retNodes[@"1011"],retNodes[@"1012"]];
    ((SPENode *) retNodes[@"1023"]).adjNodes = @[retNodes[@"OMA"],retNodes[@"KAN"]];
    ((SPENode *) retNodes[@"1016"]).adjNodes = @[retNodes[@"BUF"],retNodes[@"CLE"]];
    ((SPENode *) retNodes[@"COL"]).adjNodes = @[retNodes[@"CIN"],retNodes[@"CLE"],retNodes[@"1040"]];
    ((SPENode *) retNodes[@"1009"]).adjNodes = @[retNodes[@"MEM"],retNodes[@"NAS"]];
    ((SPENode *) retNodes[@"1002"]).adjNodes = @[retNodes[@"HOU"],retNodes[@"1036"]];
    ((SPENode *) retNodes[@"IND"]).adjNodes = @[retNodes[@"1033"],retNodes[@"1044"],retNodes[@"1040"]];
    ((SPENode *) retNodes[@"1038"]).adjNodes = @[retNodes[@"1010"],retNodes[@"LIT"]];
    ((SPENode *) retNodes[@"1045"]).adjNodes = @[retNodes[@"OKL"],retNodes[@"1003"]];
    ((SPENode *) retNodes[@"DET"]).adjNodes = @[retNodes[@"1005"]];
    ((SPENode *) retNodes[@"MKE"]).adjNodes = @[retNodes[@"CHI"],retNodes[@"1020"]];
    ((SPENode *) retNodes[@"1017"]).adjNodes = @[retNodes[@"NYC"],retNodes[@"1048"]];
    ((SPENode *) retNodes[@"NOR"]).adjNodes = @[retNodes[@"WAS"],retNodes[@"1028"]];
    ((SPENode *) retNodes[@"1031"]).adjNodes = @[retNodes[@"CHA"],retNodes[@"ATL"],retNodes[@"1019"]];
    ((SPENode *) retNodes[@"1003"]).adjNodes = @[retNodes[@"1045"],retNodes[@"1050"]];
    ((SPENode *) retNodes[@"1046"]).adjNodes = @[retNodes[@"NAS"],retNodes[@"LOU"]];
    ((SPENode *) retNodes[@"1010"]).adjNodes = @[retNodes[@"DAL"],retNodes[@"1038"]];
    ((SPENode *) retNodes[@"BUF"]).adjNodes = @[retNodes[@"1016"],retNodes[@"TOR"],retNodes[@"1001"]];
    ((SPENode *) retNodes[@"1025"]).adjNodes = @[retNodes[@"1041"],retNodes[@"TLH"]];
    ((SPENode *) retNodes[@"1018"]).adjNodes = @[retNodes[@"TOR"],retNodes[@"OTA"]];
    ((SPENode *) retNodes[@"1032"]).adjNodes = @[retNodes[@"1034"],retNodes[@"HOU"]];
    ((SPENode *) retNodes[@"KAN"]).adjNodes = @[retNodes[@"1023"],retNodes[@"1022"],retNodes[@"1050"]];
    ((SPENode *) retNodes[@"WAS"]).adjNodes = @[retNodes[@"PHI"],retNodes[@"NOR"]];
    ((SPENode *) retNodes[@"TOR"]).adjNodes = @[retNodes[@"BUF"],retNodes[@"1018"]];
    ((SPENode *) retNodes[@"STL"]).adjNodes = @[retNodes[@"1022"],retNodes[@"1033"],retNodes[@"1035"]];
    ((SPENode *) retNodes[@"CHI"]).adjNodes = @[retNodes[@"1020"],retNodes[@"MKE"],retNodes[@"1044"],retNodes[@"1029"]];
    ((SPENode *) retNodes[@"1011"]).adjNodes = @[retNodes[@"1030"],retNodes[@"NAS"],retNodes[@"1012"]];
    ((SPENode *) retNodes[@"1004"]).adjNodes = @[retNodes[@"JAX"],retNodes[@"1019"]];
    ((SPENode *) retNodes[@"MEM"]).adjNodes = @[retNodes[@"LIT"],retNodes[@"1009"],retNodes[@"1008"]];
    //end define connections ------------------------------------

    return retNodes;
}

-(NSDictionary*)getNodesJapan
{
    NSDictionary* retNodes;

    NSMutableDictionary *nodesMut = [[NSMutableDictionary alloc] init];
    NSArray *all = @[


                    // ************************** design mode ********************************************
                    [[SPENode alloc] initRoadWithId:@"2032" withXCoord:325.000000 withYCoord:2444.000000],
                    [[SPENode alloc] initCityWithId:@"MYJ" withName:R_Matsuyama withXCoord:683.000000 withYCoord:2296.000000],
                    [[SPENode alloc] initRoadWithId:@"2025" withXCoord:2426.000000 withYCoord:904.500000],
                    [[SPENode alloc] initRoadWithId:@"2011" withXCoord:2303.500000 withYCoord:1764.500000],
                    [[SPENode alloc] initRoadWithId:@"2004" withXCoord:2215.000000 withYCoord:1742.000000],
                    [[SPENode alloc] initCityWithId:@"TAT" withName:R_Tattori withXCoord:993.500000 withYCoord:1852.500000],
                    [[SPENode alloc] initCityWithId:@"KYO" withName:R_Kyoto withXCoord:1310.000000 withYCoord:1982.500000],
                    [[SPENode alloc] initCityWithId:@"KUM" withName:R_Kumamoto withXCoord:256.500000 withYCoord:2571.500000],
                    [[SPENode alloc] initCityWithId:@"NGN" withName:R_Nagano withXCoord:1805.500000 withYCoord:1550.500000],
                    [[SPENode alloc] initCityWithId:@"KOC" withName:R_Kochi withXCoord:843.500000 withYCoord:2370.500000],
                    [[SPENode alloc] initCityWithId:@"NAR" withName:R_Nara withXCoord:1314.500000 withYCoord:2073.000000],
                    [[SPENode alloc] initCityWithId:@"TKS" withName:R_Tokushima withXCoord:1052.000000 withYCoord:2234.500000],
                    [[SPENode alloc] initRoadWithId:@"2026" withXCoord:1154.000000 withYCoord:2110.500000],
                    [[SPENode alloc] initCityWithId:@"SHI" withName:R_Shizuoka withXCoord:1841.000000 withYCoord:1969.000000],
                    [[SPENode alloc] initRoadWithId:@"2033" withXCoord:304.000000 withYCoord:2278.500000],
                    [[SPENode alloc] initCityWithId:@"NII" withName:R_Niigata withXCoord:1988.000000 withYCoord:1234.000000],
                    [[SPENode alloc] initRoadWithId:@"2012" withXCoord:2242.000000 withYCoord:1454.500000],
                    [[SPENode alloc] initCityWithId:@"FKS" withName:R_Fukushima withXCoord:2271.500000 withYCoord:1271.000000],
                    [[SPENode alloc] initRoadWithId:@"2005" withXCoord:2158.500000 withYCoord:1293.000000],
                    [[SPENode alloc] initRoadWithId:@"2034" withXCoord:367.500000 withYCoord:2538.000000],
                    [[SPENode alloc] initRoadWithId:@"2027" withXCoord:908.500000 withYCoord:1984.500000],
                    [[SPENode alloc] initCityWithId:@"AKI" withName:R_Akita withXCoord:2203.500000 withYCoord:743.500000],
                    [[SPENode alloc] initCityWithId:@"MIT" withName:R_Mito withXCoord:2270.000000 withYCoord:1631.500000],
                    [[SPENode alloc] initCityWithId:@"KOF" withName:R_Kofu withXCoord:1881.000000 withYCoord:1811.500000],
                    [[SPENode alloc] initRoadWithId:@"2006" withXCoord:1954.500000 withYCoord:1355.000000],
                    [[SPENode alloc] initCityWithId:@"NAG" withName:R_Nagasaki withXCoord:90.000000 withYCoord:2585.500000],
                    [[SPENode alloc] initRoadWithId:@"2020" withXCoord:2276.000000 withYCoord:1011.000000],
                    [[SPENode alloc] initRoadWithId:@"2013" withXCoord:1877.500000 withYCoord:1441.000000],
                    [[SPENode alloc] initCityWithId:@"OSA" withName:R_Osaka withXCoord:1253.000000 withYCoord:2065.500000],
                    [[SPENode alloc] initRoadWithId:@"2035" withXCoord:787.500000 withYCoord:2108.000000],
                    [[SPENode alloc] initCityWithId:@"TOY" withName:R_Toyama withXCoord:1610.500000 withYCoord:1544.500000],
                    [[SPENode alloc] initCityWithId:@"TOK" withName:R_Tokio withXCoord:2135.500000 withYCoord:1800.500000],
                    [[SPENode alloc] initRoadWithId:@"2028" withXCoord:705.000000 withYCoord:2029.000000],
                    [[SPENode alloc] initCityWithId:@"TAK" withName:R_Takamatsu withXCoord:952.000000 withYCoord:2166.500000],
                    [[SPENode alloc] initCityWithId:@"MOR" withName:R_Morioka withXCoord:2412.500000 withYCoord:754.500000],
                    [[SPENode alloc] initCityWithId:@"AOM" withName:R_Aomori withXCoord:2331.500000 withYCoord:478.500000],
                    [[SPENode alloc] initRoadWithId:@"2014" withXCoord:1831.500000 withYCoord:1751.500000],
                    [[SPENode alloc] initRoadWithId:@"2007" withXCoord:1757.000000 withYCoord:1869.000000],
                    [[SPENode alloc] initRoadWithId:@"2021" withXCoord:2347.500000 withYCoord:646.500000],
                    [[SPENode alloc] initCityWithId:@"FKI" withName:R_Fukui withXCoord:1400.000000 withYCoord:1691.500000],
                    [[SPENode alloc] initCityWithId:@"GIF" withName:R_Gifu withXCoord:1515.500000 withYCoord:1869.000000],
                    [[SPENode alloc] initCityWithId:@"SAG" withName:R_Saga withXCoord:178.500000 withYCoord:2453.000000],
                    [[SPENode alloc] initRoadWithId:@"2029" withXCoord:875.000000 withYCoord:1876.000000],
                    [[SPENode alloc] initCityWithId:@"YGT" withName:R_Yamagata withXCoord:2250.000000 withYCoord:1136.500000],
                    [[SPENode alloc] initCityWithId:@"MAE" withName:R_Maebashi withXCoord:1985.000000 withYCoord:1624.000000],
                    [[SPENode alloc] initCityWithId:@"OIT" withName:R_Oita withXCoord:445.000000 withYCoord:2460.000000],
                    [[SPENode alloc] initRoadWithId:@"2022" withXCoord:860.500000 withYCoord:2267.000000],
                    [[SPENode alloc] initCityWithId:@"YOK" withName:R_Yokohama withXCoord:2096.000000 withYCoord:1854.000000],
                    [[SPENode alloc] initRoadWithId:@"2008" withXCoord:2013.500000 withYCoord:1865.500000],
                    [[SPENode alloc] initCityWithId:@"MAT" withName:R_Matsue withXCoord:742.000000 withYCoord:1857.000000],
                    [[SPENode alloc] initRoadWithId:@"2001" withXCoord:1888.000000 withYCoord:1915.500000],
                    [[SPENode alloc] initCityWithId:@"OKA" withName:R_Okayama withXCoord:927.000000 withYCoord:2078.500000],
                    [[SPENode alloc] initCityWithId:@"UTS" withName:R_Utsunomia withXCoord:2156.000000 withYCoord:1576.500000],
                    [[SPENode alloc] initRoadWithId:@"2030" withXCoord:1173.000000 withYCoord:1908.500000],
                    [[SPENode alloc] initRoadWithId:@"2023" withXCoord:2413.500000 withYCoord:1047.500000],
                    [[SPENode alloc] initRoadWithId:@"2009" withXCoord:1720.000000 withYCoord:1999.000000],
                    [[SPENode alloc] initCityWithId:@"FUK" withName:R_Fukuoka withXCoord:198.000000 withYCoord:2362.500000],
                    [[SPENode alloc] initCityWithId:@"YAM" withName:R_Yamaguchi withXCoord:425.500000 withYCoord:2208.000000],
                    [[SPENode alloc] initRoadWithId:@"2002" withXCoord:1426.500000 withYCoord:1953.000000],
                    [[SPENode alloc] initRoadWithId:@"2031" withXCoord:1084.000000 withYCoord:2036.000000],
                    [[SPENode alloc] initCityWithId:@"SEN" withName:R_Sendai withXCoord:2359.000000 withYCoord:1138.500000],
                    [[SPENode alloc] initRoadWithId:@"2024" withXCoord:2283.000000 withYCoord:894.500000],
                    [[SPENode alloc] initCityWithId:@"NGY" withName:R_Nagoya withXCoord:1544.000000 withYCoord:1939.000000],
                    [[SPENode alloc] initCityWithId:@"KAN" withName:R_Kanazawa withXCoord:1493.000000 withYCoord:1559.500000],
                    [[SPENode alloc] initRoadWithId:@"2010" withXCoord:1450.000000 withYCoord:1830.000000],
                    [[SPENode alloc] initRoadWithId:@"2003" withXCoord:1489.500000 withYCoord:1991.500000],
                    [[SPENode alloc] initCityWithId:@"CHI" withName:R_Chiba withXCoord:2205.000000 withYCoord:1822.500000],
                    [[SPENode alloc] initCityWithId:@"TSU" withName:R_Tsu withXCoord:1455.000000 withYCoord:2058.000000],
                    [[SPENode alloc] initCityWithId:@"HIR" withName:R_Hiroshima withXCoord:625.500000 withYCoord:2150.500000],


                     ];

    for(int c = 0; c < [all count]; c++)
    {
        SPENode *n = (SPENode *)all[c];

        if(n.isCity)
        {
            n.xCoord +=15;
            n.yCoord +=15;
            [nodesMut setObject:n forKey:n.nodeId];
        }
        else
        {
            n.xCoord +=15;
            n.yCoord +=15;
            n.name = [NSString stringWithFormat:@"Road %@", n.name];
            [nodesMut setObject:n forKey:n.nodeId];
        }
    }

    retNodes = [nodesMut copy];

    //define connections ----------------------------------------



   ((SPENode *) retNodes[@"2032"]).adjNodes = @[retNodes[@"OIT"],retNodes[@"SAG"]];
   ((SPENode *) retNodes[@"MYJ"]).adjNodes = @[retNodes[@"2022"]];
   ((SPENode *) retNodes[@"2025"]).adjNodes = @[retNodes[@"MOR"],retNodes[@"2023"]];
   ((SPENode *) retNodes[@"2011"]).adjNodes = @[retNodes[@"CHI"],retNodes[@"MIT"]];
   ((SPENode *) retNodes[@"2004"]).adjNodes = @[retNodes[@"TOK"],retNodes[@"MIT"]];
   ((SPENode *) retNodes[@"TAT"]).adjNodes = @[retNodes[@"2029"],retNodes[@"2030"]];
   ((SPENode *) retNodes[@"KYO"]).adjNodes = @[retNodes[@"OSA"],retNodes[@"NAR"],retNodes[@"2002"],retNodes[@"2030"]];
   ((SPENode *) retNodes[@"KUM"]).adjNodes = @[retNodes[@"SAG"],retNodes[@"2034"]];
   ((SPENode *) retNodes[@"NGN"]).adjNodes = @[retNodes[@"TOY"],retNodes[@"MAE"],retNodes[@"2014"],retNodes[@"2013"]];
   ((SPENode *) retNodes[@"KOC"]).adjNodes = @[retNodes[@"2022"]];
   ((SPENode *) retNodes[@"NAR"]).adjNodes = @[retNodes[@"OSA"],retNodes[@"KYO"],retNodes[@"TSU"]];
   ((SPENode *) retNodes[@"TKS"]).adjNodes = @[retNodes[@"2026"],retNodes[@"TAK"]];
   ((SPENode *) retNodes[@"2026"]).adjNodes = @[retNodes[@"OSA"],retNodes[@"TKS"]];
   ((SPENode *) retNodes[@"SHI"]).adjNodes = @[retNodes[@"2009"],retNodes[@"2001"]];
   ((SPENode *) retNodes[@"2033"]).adjNodes = @[retNodes[@"FUK"],retNodes[@"YAM"]];
   ((SPENode *) retNodes[@"NII"]).adjNodes = @[retNodes[@"2006"],retNodes[@"2005"]];
   ((SPENode *) retNodes[@"2012"]).adjNodes = @[retNodes[@"UTS"],retNodes[@"FKS"]];
   ((SPENode *) retNodes[@"FKS"]).adjNodes = @[retNodes[@"SEN"],retNodes[@"YGT"],retNodes[@"2005"],retNodes[@"2012"]];
   ((SPENode *) retNodes[@"2005"]).adjNodes = @[retNodes[@"NII"],retNodes[@"FKS"]];
   ((SPENode *) retNodes[@"2034"]).adjNodes = @[retNodes[@"KUM"],retNodes[@"OIT"]];
   ((SPENode *) retNodes[@"2027"]).adjNodes = @[retNodes[@"2029"],retNodes[@"OKA"]];
   ((SPENode *) retNodes[@"AKI"]).adjNodes = @[retNodes[@"2024"],retNodes[@"2021"]];
   ((SPENode *) retNodes[@"MIT"]).adjNodes = @[retNodes[@"UTS"],retNodes[@"2004"],retNodes[@"2011"]];
   ((SPENode *) retNodes[@"KOF"]).adjNodes = @[retNodes[@"2001"],retNodes[@"2008"],retNodes[@"2014"]];
   ((SPENode *) retNodes[@"2006"]).adjNodes = @[retNodes[@"2013"],retNodes[@"NII"]];
   ((SPENode *) retNodes[@"NAG"]).adjNodes = @[retNodes[@"SAG"]];
   ((SPENode *) retNodes[@"2020"]).adjNodes = @[retNodes[@"YGT"],retNodes[@"2024"]];
   ((SPENode *) retNodes[@"2013"]).adjNodes = @[retNodes[@"NGN"],retNodes[@"2006"]];
   ((SPENode *) retNodes[@"OSA"]).adjNodes = @[retNodes[@"KYO"],retNodes[@"NAR"],retNodes[@"2031"],retNodes[@"2026"]];
   ((SPENode *) retNodes[@"2035"]).adjNodes = @[retNodes[@"HIR"],retNodes[@"OKA"]];
   ((SPENode *) retNodes[@"TOY"]).adjNodes = @[retNodes[@"KAN"],retNodes[@"NGN"]];
   ((SPENode *) retNodes[@"TOK"]).adjNodes = @[retNodes[@"CHI"],retNodes[@"YOK"],retNodes[@"2004"]];
   ((SPENode *) retNodes[@"2028"]).adjNodes = @[retNodes[@"HIR"],retNodes[@"MAT"]];
   ((SPENode *) retNodes[@"TAK"]).adjNodes = @[retNodes[@"TKS"],retNodes[@"2022"]];
   ((SPENode *) retNodes[@"MOR"]).adjNodes = @[retNodes[@"2025"],retNodes[@"2021"]];
   ((SPENode *) retNodes[@"AOM"]).adjNodes = @[retNodes[@"2021"]];
   ((SPENode *) retNodes[@"2014"]).adjNodes = @[retNodes[@"KOF"],retNodes[@"NGN"],retNodes[@"2007"]];
   ((SPENode *) retNodes[@"2007"]).adjNodes = @[retNodes[@"GIF"],retNodes[@"2014"]];
   ((SPENode *) retNodes[@"2021"]).adjNodes = @[retNodes[@"AKI"],retNodes[@"AOM"],retNodes[@"MOR"]];
   ((SPENode *) retNodes[@"FKI"]).adjNodes = @[retNodes[@"KAN"],retNodes[@"2010"]];
   ((SPENode *) retNodes[@"GIF"]).adjNodes = @[retNodes[@"NGY"],retNodes[@"2010"],retNodes[@"2007"]];
   ((SPENode *) retNodes[@"SAG"]).adjNodes = @[retNodes[@"NAG"],retNodes[@"KUM"],retNodes[@"FUK"],retNodes[@"2032"]];
   ((SPENode *) retNodes[@"2029"]).adjNodes = @[retNodes[@"MAT"],retNodes[@"TAT"],retNodes[@"2027"]];
   ((SPENode *) retNodes[@"YGT"]).adjNodes = @[retNodes[@"SEN"],retNodes[@"FKS"],retNodes[@"2020"]];
   ((SPENode *) retNodes[@"MAE"]).adjNodes = @[retNodes[@"NGN"],retNodes[@"UTS"]];
   ((SPENode *) retNodes[@"OIT"]).adjNodes = @[retNodes[@"2034"],retNodes[@"2032"]];
   ((SPENode *) retNodes[@"2022"]).adjNodes = @[retNodes[@"TAK"],retNodes[@"KOC"],retNodes[@"MYJ"]];
   ((SPENode *) retNodes[@"YOK"]).adjNodes = @[retNodes[@"TOK"],retNodes[@"2008"]];
   ((SPENode *) retNodes[@"2008"]).adjNodes = @[retNodes[@"KOF"],retNodes[@"YOK"]];
   ((SPENode *) retNodes[@"MAT"]).adjNodes = @[retNodes[@"2028"],retNodes[@"2029"]];
   ((SPENode *) retNodes[@"2001"]).adjNodes = @[retNodes[@"SHI"],retNodes[@"KOF"]];
   ((SPENode *) retNodes[@"OKA"]).adjNodes = @[retNodes[@"2035"],retNodes[@"2027"],retNodes[@"2031"]];
   ((SPENode *) retNodes[@"UTS"]).adjNodes = @[retNodes[@"MAE"],retNodes[@"MIT"],retNodes[@"2012"]];
   ((SPENode *) retNodes[@"2030"]).adjNodes = @[retNodes[@"TAT"],retNodes[@"KYO"]];
   ((SPENode *) retNodes[@"2023"]).adjNodes = @[retNodes[@"2025"],retNodes[@"SEN"]];
   ((SPENode *) retNodes[@"2009"]).adjNodes = @[retNodes[@"NGY"],retNodes[@"SHI"]];
   ((SPENode *) retNodes[@"FUK"]).adjNodes = @[retNodes[@"SAG"],retNodes[@"2033"]];
   ((SPENode *) retNodes[@"YAM"]).adjNodes = @[retNodes[@"2033"],retNodes[@"HIR"]];
   ((SPENode *) retNodes[@"2002"]).adjNodes = @[retNodes[@"KYO"],retNodes[@"2010"],retNodes[@"2003"]];
   ((SPENode *) retNodes[@"2031"]).adjNodes = @[retNodes[@"OKA"],retNodes[@"OSA"]];
   ((SPENode *) retNodes[@"SEN"]).adjNodes = @[retNodes[@"YGT"],retNodes[@"FKS"],retNodes[@"2023"]];
   ((SPENode *) retNodes[@"2024"]).adjNodes = @[retNodes[@"2020"],retNodes[@"AKI"]];
   ((SPENode *) retNodes[@"NGY"]).adjNodes = @[retNodes[@"GIF"],retNodes[@"2003"],retNodes[@"2009"]];
   ((SPENode *) retNodes[@"KAN"]).adjNodes = @[retNodes[@"TOY"],retNodes[@"FKI"]];
   ((SPENode *) retNodes[@"2010"]).adjNodes = @[retNodes[@"2002"],retNodes[@"FKI"],retNodes[@"GIF"]];
   ((SPENode *) retNodes[@"2003"]).adjNodes = @[retNodes[@"2002"],retNodes[@"NGY"],retNodes[@"TSU"]];
   ((SPENode *) retNodes[@"CHI"]).adjNodes = @[retNodes[@"TOK"],retNodes[@"2011"]];
   ((SPENode *) retNodes[@"TSU"]).adjNodes = @[retNodes[@"2003"],retNodes[@"NAR"]];
   ((SPENode *) retNodes[@"HIR"]).adjNodes = @[retNodes[@"YAM"],retNodes[@"2028"],retNodes[@"2035"]];
    //end define connections ------------------------------------
    
    return retNodes;
}

@end
