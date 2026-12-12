//
//  SPEBoardViewController.m
//  Spedition
//
//  Created by Hanzzo on 20.2.2014.
//  Copyright (c) 2014 Caputxa. All rights reserved.
//

#import "SPEBoardViewController.h"
#import "SPEViewController.h"
#import "SPEGameOverViewController.h"
#import "SPEAcquireContractDelegate.h"

#import <AudioToolbox/AudioServices.h>


@interface SPEBoardViewController () <UIScrollViewDelegate, SPEGameEndDelegate, SPEAcquireContractDelegate>
@property (weak, nonatomic) IBOutlet UIScrollView *boardScrollView;
@property (weak, nonatomic) IBOutlet UILabel *loadingLabel;

@property (nonatomic) NSMutableArray* candidatesToLoad;
@property (nonatomic) NSMutableArray* candidatesToUnload;

@property CGFloat AIDelay;
@property NSArray* AIShoppingQueue;
@property BOOL AIInAuction;
@property BOOL inAuction;
@property NSUInteger auctionBidCount;

@end

@implementation SPEBoardViewController

TruckType newTruckType;
CGFloat _screenWidth;
CGFloat _screenHeight;
CGFloat _screenCenterX;
CGFloat _screenCenterY;


#pragma mark ------------- getRects -----------------

- (CGRect)getRectForMyContractsBoard
{
    if(_screenWidth < 500) //iphone 4
    {
        return CGRectMake(
                          _screenWidth -1*(UI_BOARD_WIDTH) - UI_CONTRACT_CARD_PADDING/2 + UI_BOARD_SLIDE_AWAY_OFFSET,
                          UI_BOARD_Y_OFFSET + UI_PLAYER_BOARD_HEIGHT,
                          UI_BOARD_WIDTH,
                          UI_CONTRACT_CARD_HEIGHT *2.2
                          );
    }
    else
    {
        return CGRectMake(
                          _screenWidth -1*(UI_BOARD_WIDTH) - UI_CONTRACT_CARD_PADDING/2 + UI_BOARD_SLIDE_AWAY_OFFSET,
                          UI_BOARD_Y_OFFSET,
                          UI_BOARD_WIDTH,
                          [self getBoardHeight]
                          );
    }
}


- (CGFloat)getBoardHeight
{

    CGFloat boardHeight;
    if(UI_USER_INTERFACE_IDIOM() == UIUserInterfaceIdiomPad)
    {
        boardHeight = UI_CONTRACT_CARD_HEIGHT*GE_OFFERED_CONTRACTS + UI_CONTRACT_CARD_PADDING*GE_OFFERED_CONTRACTS + UI_CONTRACT_CARD_PADDING + UI_BOARD_CONTENT_OFFSET;
    }
    else
    {
        boardHeight = _screenHeight - 50;
    }
    return boardHeight;
}

- (CGRect)getRectForActionBoard
{

//    return CGRectMake(
//                      self.view.bounds.size.width - UI_CONTRACT_CARD_WIDTH - UI_CONTRACT_CARD_PADDING*2 - UI_CONTRACT_CARD_PADDING/2 + UI_BOARD_SLIDE_AWAY_OFFSET -10,
//                      self.view.bounds.size.height - UI_ACTION_BUTTON_HEIGHT - UI_CONTRACT_CARD_PADDING/2 -10,
//                      UI_CONTRACT_CARD_WIDTH + UI_CONTRACT_CARD_PADDING*2,
//                      UI_ACTION_BUTTON_HEIGHT);

    //-----center
    return CGRectMake(

                      _screenCenterX - UI_ACTION_BUTTON_WIDTH/2 + UI_BOARD_SLIDE_AWAY_OFFSET,
                      _screenHeight - UI_ACTION_BUTTON_HEIGHT - 10.0,
                      UI_ACTION_BUTTON_WIDTH,
                      UI_ACTION_BUTTON_HEIGHT);

    //-----board's center
//    return CGRectMake(
//
//                      self.view.bounds.size.width
//                      - UI_CONTRACT_CARD_WIDTH -3
//                      - UI_CONTRACT_CARD_PADDING*2.5
//                      + UI_CONTRACT_CARD_WIDTH/2
//                      + UI_CONTRACT_CARD_PADDING
//                      - 20.0
//                      + UI_BOARD_SLIDE_AWAY_OFFSET ,
//                      self.view.bounds.size.height - UI_ACTION_BUTTON_HEIGHT - UI_ACTION_BUTTON_HEIGHT/2,
//                      UI_ACTION_BUTTON_WIDTH,
//                      UI_ACTION_BUTTON_HEIGHT);

//right corner
//    return CGRectMake(
//
//                      self.view.bounds.size.width - UI_ACTION_BUTTON_WIDTH - 10 + UI_BOARD_SLIDE_AWAY_OFFSET,
//                      self.view.bounds.size.height - UI_ACTION_BUTTON_HEIGHT - UI_ACTION_BUTTON_HEIGHT/2,
//                      UI_ACTION_BUTTON_WIDTH,
//                      UI_ACTION_BUTTON_HEIGHT);
}

- (CGRect)getRectForPlayerBoardWithIndex:(int)index
{
    return CGRectMake(
                      UI_CONTRACT_CARD_PADDING/2 - UI_BOARD_SLIDE_AWAY_OFFSET,
                      UI_PLAYER_BOARD_Y_OFFSET + index*UI_PLAYER_BOARD_HEIGHT + index*UI_PLAYER_BOARD_PADDING,
                      UI_PLAYER_BOARD_WIDTH,
                      UI_PLAYER_BOARD_HEIGHT
                      );
}

-(CGRect)getRectForAuction
{

    CGRect ret = CGRectMake(
                      UI_CONTRACT_CARD_PADDING/2 - UI_BOARD_SLIDE_AWAY_OFFSET,
                      UI_AUCTION_BOARD_Y_OFFSET,
                      UI_AUCTION_BOARD_WIDTH,
                      ((UI_AUCTION_BOARD_HEIGHT + UI_AUCTION_PV_PAD) * [self.game.players count]) + UI_AUCTION_BOARD_CONTENT_OFFSET
                      );
    return ret;
}

- (CGRect)getRectForConfirmDialog
{
    return CGRectMake(0,0, 400, 80); //80
}

#pragma mark --------------- properties initializers ---------------



-(NSMutableArray*)candidatesToLoad
{
    if(!_candidatesToLoad) _candidatesToLoad = [NSMutableArray array];
    return _candidatesToLoad;
}

-(NSMutableArray*)candidatesToUnload
{
    if(!_candidatesToUnload) _candidatesToUnload = [NSMutableArray array];
    return _candidatesToUnload;
}

- (SPEMapView *)map
{
    if(!_map) _map = [[SPEMapView alloc] initWithFrame:CGRectMake(0, 0, MAP_WIDTH, MAP_HEIGHT) withMapType:self.game.mapType];
    return _map;
}

- (SPEOfferedContractsView *)offersView
{
    if(!_offersView)
    {
        _offersView = [[SPEOfferedContractsView alloc] initWithFrame:[self getRectForMyContractsBoard]];

        UISwipeGestureRecognizer* swipeAway = [[UISwipeGestureRecognizer alloc] initWithTarget:self action:@selector(swapBoards)];
        swipeAway.direction = UISwipeGestureRecognizerDirectionRight;
        [_offersView.border addGestureRecognizer:swipeAway];

        UITapGestureRecognizer* toggleHide = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(toggleBoard)];
        [_offersView.hideBoard.hideButton addGestureRecognizer:toggleHide];

        UITapGestureRecognizer* toggleSwap = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(swapBoards)];
        [_offersView.swapBoard.swapButton addGestureRecognizer:toggleSwap];

        UITapGestureRecognizer* edgeJump = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(edgeTap)];
        [_offersView.edgeView addGestureRecognizer:edgeJump];
    }
    return _offersView;
}

-(SPEAuctionView *)auctionView
{
    if(!_auctionView)
    {
        _auctionView = [[SPEAuctionView alloc] initWithFrame:[self getRectForAuction] withGame:self.game];

        UITapGestureRecognizer *bid1 = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(tapBid:)];
        [_auctionView.player1BidButton addGestureRecognizer:bid1];

        UITapGestureRecognizer *bid2 = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(tapBid:)];
        [_auctionView.player2BidButton addGestureRecognizer:bid2];

        UITapGestureRecognizer *bid3 = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(tapBid:)];
        [_auctionView.player3BidButton addGestureRecognizer:bid3];

        UITapGestureRecognizer *bid4 = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(tapBid:)];
        [_auctionView.player4BidButton addGestureRecognizer:bid4];

        UITapGestureRecognizer *pass1 = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(tapPass:)];
        [_auctionView.player1PassButton addGestureRecognizer:pass1];

        UITapGestureRecognizer *pass2 = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(tapPass:)];
        [_auctionView.player2PassButton addGestureRecognizer:pass2];

        UITapGestureRecognizer *pass3 = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(tapPass:)];
        [_auctionView.player3PassButton addGestureRecognizer:pass3];

        UITapGestureRecognizer *pass4 = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(tapPass:)];
        [_auctionView.player4PassButton addGestureRecognizer:pass4];


//        UISwipeGestureRecognizer* swipeAway = [[UISwipeGestureRecognizer alloc] initWithTarget:self action:@selector(swapBoards)];
//        swipeAway.direction = UISwipeGestureRecognizerDirectionRight;
//        [_auctionView.border addGestureRecognizer:swipeAway];

        //UITapGestureRecognizer* toggleHide = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(toggleBoard)];
        //[_auctionView.hideBoard.hideButton addGestureRecognizer:toggleHide];
        //_auctionView.hideBoard.hideButton.hidden = YES;

//        UITapGestureRecognizer* toggleSwap = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(swapBoards)];
//        [_auctionView.swapBoard.swapButton addGestureRecognizer:toggleSwap];

    }
    return _auctionView;
}

- (SPEActionBoardView *)actionBoardView
{
    if(!_actionBoardView) _actionBoardView = [[SPEActionBoardView alloc] initWithFrame:[self getRectForActionBoard]];
    return _actionBoardView;
}

- (void)initPlayerContractBoards
{
    if([self.game.players count]>0)
    {
        _myContractsView1 = [[SPEMyContractsView alloc] initWithFrame:[self getRectForMyContractsBoard]];

        UISwipeGestureRecognizer* swipeAway = [[UISwipeGestureRecognizer alloc] initWithTarget:self action:@selector(swapBoards)];
        swipeAway.direction = UISwipeGestureRecognizerDirectionRight;
        [_myContractsView1.border addGestureRecognizer:swipeAway];

        UITapGestureRecognizer* toggleHide = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(toggleBoard)];
        [_myContractsView1.hideBoard.hideButton addGestureRecognizer:toggleHide];

        UITapGestureRecognizer* toggleSwap = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(swapBoards)];
        [_myContractsView1.swapBoard.swapButton addGestureRecognizer:toggleSwap];

        UITapGestureRecognizer* edgeJump = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(edgeTap)];
        [_myContractsView1.edgeView addGestureRecognizer:edgeJump];

    }
    if([self.game.players count]>1)
    {
        _myContractsView2 = [[SPEMyContractsView alloc] initWithFrame:[self getRectForMyContractsBoard]];

        UISwipeGestureRecognizer* swipeAway = [[UISwipeGestureRecognizer alloc] initWithTarget:self action:@selector(swapBoards)];
        swipeAway.direction = UISwipeGestureRecognizerDirectionRight;
        [_myContractsView2.border addGestureRecognizer:swipeAway];

        UITapGestureRecognizer* toggleHide = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(toggleBoard)];
        [_myContractsView2.hideBoard.hideButton addGestureRecognizer:toggleHide];

        UITapGestureRecognizer* toggleSwap = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(swapBoards)];
        [_myContractsView2.swapBoard.swapButton addGestureRecognizer:toggleSwap];

    }
    if([self.game.players count]>2)
    {
        _myContractsView3 = [[SPEMyContractsView alloc] initWithFrame:[self getRectForMyContractsBoard]];

        UISwipeGestureRecognizer* swipeAway = [[UISwipeGestureRecognizer alloc] initWithTarget:self action:@selector(swapBoards)];
        swipeAway.direction = UISwipeGestureRecognizerDirectionRight;
        [_myContractsView3.border addGestureRecognizer:swipeAway];

        UITapGestureRecognizer* toggleHide = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(toggleBoard)];
        [_myContractsView3.hideBoard.hideButton addGestureRecognizer:toggleHide];

        UITapGestureRecognizer* toggleSwap = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(swapBoards)];
        [_myContractsView3.swapBoard.swapButton addGestureRecognizer:toggleSwap];
    }
    if([self.game.players count]>3)
    {
        _myContractsView4 = [[SPEMyContractsView alloc] initWithFrame:[self getRectForMyContractsBoard]];

        UISwipeGestureRecognizer* swipeAway = [[UISwipeGestureRecognizer alloc] initWithTarget:self action:@selector(swapBoards)];
        swipeAway.direction = UISwipeGestureRecognizerDirectionRight;
        [_myContractsView4.border addGestureRecognizer:swipeAway];

        UITapGestureRecognizer* toggleHide = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(toggleBoard)];
        [_myContractsView4.hideBoard.hideButton addGestureRecognizer:toggleHide];

        UITapGestureRecognizer* toggleSwap = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(swapBoards)];
        [_myContractsView4.swapBoard.swapButton addGestureRecognizer:toggleSwap];
    }
}

- (void)initPlayerBoards
{
    NSInteger curPlayerIdx = [self.game.players indexOfObject:self.game.playerOnTurn];
    NSInteger cntPlayers = [self.game.players count];

    if([self.game.players count]>0)
    {
        _playerInfo1 = [[SPEPlayerView alloc] initWithFrame:[self getRectForPlayerBoardWithIndex:0]
                                                 withPlayer:[self.game.players objectAtIndex:0]
                                           withCurrencyCode:[self.game getCurrencyCode]];

        _playerInfo1.queueIndex = 0-curPlayerIdx < 0? 0-curPlayerIdx+cntPlayers : 0-curPlayerIdx;

        UITapGestureRecognizer *tapBuy = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(tapBuyTruck)];
        [_playerInfo1.buyButton addGestureRecognizer:tapBuy];

        UITapGestureRecognizer *tapPlayer = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(tapLocatePlayer:)];
        [_playerInfo1 addGestureRecognizer:tapPlayer];


    }
    if([self.game.players count]>1)
    {
        _playerInfo2 = [[SPEPlayerView alloc] initWithFrame:[self getRectForPlayerBoardWithIndex:1]
                                                 withPlayer:[self.game.players objectAtIndex:1]
                                           withCurrencyCode:[self.game getCurrencyCode]];

        _playerInfo2.queueIndex = 1-curPlayerIdx < 0? 1-curPlayerIdx+cntPlayers : 1-curPlayerIdx;

        UITapGestureRecognizer *tapBuy = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(tapBuyTruck)];
        [_playerInfo2.buyButton addGestureRecognizer:tapBuy];

        UITapGestureRecognizer *tapPlayer = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(tapLocatePlayer:)];
        [_playerInfo2 addGestureRecognizer:tapPlayer];
    }
    if([self.game.players count]>2)
    {
        _playerInfo3 = [[SPEPlayerView alloc] initWithFrame:[self getRectForPlayerBoardWithIndex:2]
                                                 withPlayer:[self.game.players objectAtIndex:2]
                                           withCurrencyCode:[self.game getCurrencyCode]];

        _playerInfo3.queueIndex = 2-curPlayerIdx < 0? 2-curPlayerIdx+cntPlayers : 2-curPlayerIdx;

        UITapGestureRecognizer *tapBuy = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(tapBuyTruck)];
        [_playerInfo3.buyButton addGestureRecognizer:tapBuy];

        UITapGestureRecognizer *tapPlayer = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(tapLocatePlayer:)];
        [_playerInfo3 addGestureRecognizer:tapPlayer];
    }
    if([self.game.players count]>3)
    {
        _playerInfo4 = [[SPEPlayerView alloc] initWithFrame:[self getRectForPlayerBoardWithIndex:3]
                                                 withPlayer:[self.game.players objectAtIndex:3]
                                           withCurrencyCode:[self.game getCurrencyCode]];

        _playerInfo4.queueIndex = 3-curPlayerIdx < 0? 3-curPlayerIdx+cntPlayers : 3-curPlayerIdx;

        UITapGestureRecognizer *tapBuy = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(tapBuyTruck)];
        [_playerInfo4.buyButton addGestureRecognizer:tapBuy];

        UITapGestureRecognizer *tapPlayer = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(tapLocatePlayer:)];
        [_playerInfo4 addGestureRecognizer:tapPlayer];
    }
}

-(SPEConfirmDialog *)confirmDialog
{
    if(!_confirmDialog)
    {
        _confirmDialog = [[SPEConfirmDialog alloc] initWithFrame:[self getRectForConfirmDialog]];
        [_confirmDialog setCenter:self.view.center];
        [_confirmDialog.message setAdjustsFontSizeToFitWidth:YES];
    }
    return _confirmDialog;
}

-(UIView *)dim
{
    if(!_dim)
    {
        _dim = [[UIView alloc] initWithFrame:self.view.frame];
        _dim.backgroundColor = [UIColor blackColor];
        _dim.alpha = UI_DIM_ALPHA;
    }
    return _dim;
}

- (SPEDebugView *)debugView
{
    if(!_debugView)
    {
        _debugView = [[SPEDebugView alloc] initWithFrame:CGRectMake(100, 100, 500,100)];
        _debugView.info = [NSString stringWithFormat:@"width=%f height=%f",self.view.bounds.size.width,self.view.bounds.size.height];
    }
    return _debugView;
}

-(SPELogView *)logView
{
    if(!_logView)
    {

        _logView = [[SPELogView alloc] initWithFrame: CGRectMake(
                                                                 _screenWidth/2-_screenWidth/2/2,
                                                                 _screenHeight-UI_LOG_HEIGHT,
                                                                 _screenWidth/2,
                                                                 UI_LOG_HEIGHT)];

    }
    return _logView;
}

#pragma mark --------------- preparations ---------------



- (void)prepareBoard
{
    //p--------------repare scroll view--------------
    self.boardScrollView.contentSize = CGSizeMake(MAP_WIDTH,MAP_HEIGHT);
    self.boardScrollView.minimumZoomScale = 0.25;
    self.boardScrollView.maximumZoomScale = 0.75;
    //self.boardScrollView.minimumZoomScale = 0.5;
    //self.boardScrollView.maximumZoomScale = 2;
    self.boardScrollView.bounces = NO;
    self.boardScrollView.bouncesZoom = NO;
    self.boardScrollView.delegate = self;

    //--------------add nodes to map--------------
    self.map.nodes = self.game.nodes;

    //--------------draw lines--------------
    [self.map drawLinesLayer];

    //--------------draw nodes--------------
    for (SPENode *n  in [self.game.nodes allValues])
    {
        SPENodeView *nodeView = [[SPENodeView alloc] initWithNode:n ];
        nodeView.userInteractionEnabled = n.isCity || self.game.roadsAreClickable;
        UITapGestureRecognizer *tapNode = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(tapNode:)];
        [nodeView addGestureRecognizer:tapNode];
        [self.map addSubview:nodeView];
    }

    //--------------add map to scrollview--------------
    [self.boardScrollView addSubview:self.map];

    //--------------draw offered contracts--------------
    [self.view addSubview:self.offersView];
    for(SPEContract *contr in self.game.offeredContracts)
    {
        [self drawNewContractCard:contr onBoard:self.offersView];
    }
    [self.offersView.deckLabel setText:[NSString stringWithFormat:@"%lu", (unsigned long)self.game.cardsLeftInDeck]];
    [self.offersView slideInFromDirection:right];

    //----------------------auction
    [self.view addSubview:self.auctionView];

    //--------------draw players & their boards--------------
    [self initPlayerContractBoards];
    [self initPlayerBoards];
    int plr = 0;
    for(SPEPlayer *player in self.game.players)
    {
        [self.map addPlayerLayerForPlayerIndex:plr forPlayer:player];        //add player layer
        [self.view addSubview: [self getPlayerContractBoardForIndex:plr]];   //add player myContracts board

        for(SPEContract* playerContract in player.contracts)                //draw player's contracts (e.g.from saved game)
        {
            BOOL loadCandidate = player.position == playerContract.fromNode && !playerContract.isLoaded;
            [self drawNewContractCard:playerContract onBoard:[self getPlayerContractBoardForIndex:plr] isLoadCandidate:loadCandidate];
        }

        [self.view addSubview: [self getPlayerBoardForIndex:plr]];           //add player info board

        [[self getPlayerBoardForIndex:plr] slideInFromDirection:left];
        plr++;
    }


    //--------------add swap button ----------------------
//    [self.view addSubview:self.swapBoard1];
//    [self.swapBoard1 slideInFromDirection:right];
//    [self.view addSubview:self.swapBoard2];

    //--------------add hide button ----------------------
//    [self.view addSubview:self.hideBoard1];
//    [self.hideBoard1 slideInFromDirection:right];
//    [self.view addSubview:self.hideBoard2];

    //--------------draw action board--------------
    [self.view addSubview:self.actionBoardView];
    [self.actionBoardView slideInFromDirection:right];
    UITapGestureRecognizer *tapEnd = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(tapEndButton:)];
    [self.actionBoardView.endTurnButton addGestureRecognizer:tapEnd];
    UITapGestureRecognizer *tapDice = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(tapDice:)];
    [self.actionBoardView.rollDiceButton addGestureRecognizer:tapDice];

    //--------------add debug layer--------------
    //[self.view addSubview:self.debugView];
    //self.debugView.x1 = [NSString stringWithFormat:@"map x=%f", self.map.frame.origin.x];
    //self.debugView.y1 = [NSString stringWithFormat:@"map y=%f", self.map.frame.origin.y];

    self.boardScrollView.zoomScale = MAP_INITIAL_ZOOMSCALE;

    //---------------quit button----------------------
    CGRect rectB;
    NSString* title;

    if(isiPhone())
    {
        title = @"👈";
        rectB = CGRectMake(5, _screenHeight-35, 30, 30);
    }
    else
    {
        title = R_QUIT;
        rectB = CGRectMake(5, _screenHeight-35, 140, 30);
    }
    UIButton *settingsButton = [[UIButton alloc] initWithFrame:rectB];
    [settingsButton setTitle:title forState:UIControlStateNormal];
    [settingsButton.layer setBorderColor:[UIColor whiteColor].CGColor];
    [settingsButton.layer setBorderWidth:1.0];
    [settingsButton.layer setCornerRadius:UI_BUTTON_RADIUS];
    [settingsButton setBackgroundColor:[[UIColor blackColor] colorWithAlphaComponent:UI_QUIT_BUTTON_ALPHA]];

    settingsButton.titleLabel.font = UI_CONTRACT_FONT20;
    UITapGestureRecognizer *tapSettings = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(tapInGameSettings)];
    [settingsButton addGestureRecognizer:tapSettings];
    [self.view addSubview:settingsButton];
    //------------------------------------------------------------

    //log
    self.logView.hidden = YES;
    [self.view insertSubview:self.logView belowSubview:self.actionBoardView]; //LOG VIEW IS just for road closed messagae

    //city balloon
    [self.map drawCityBaloonAtNode:self.game.playerOnTurn.position scrollViewContentOffset:self.boardScrollView.contentOffset];

    //[self scrollToCurrentPlayer];

    if(self.game.playerOnTurn.isAI)
    {
        self.actionBoardView.endTurnButton.enabled = NO;
        self.actionBoardView.rollDiceButton.enabled = NO;
        self.actionBoardView.endTurnButton.hidden = YES;
        self.actionBoardView.rollDiceButton.hidden = YES;

        [self playAI];
    }

    //----------------------------------------------------------------------
    //----------------------------------------------------------------------
    //-----------------------DEBUG THINGS-----------------------------------

//    //--------------add contract button TEMP----------------------
//    rectB = CGRectMake(20, 200, 100, 19);
//    UIButton *cardb = [[UIButton alloc] initWithFrame:rectB];
//    [cardb setTitle:@"CARD" forState:UIControlStateNormal];
//    cardb.backgroundColor = [UIColor blueColor];
//    [cardb setTitleColor:[UIColor blackColor] forState:UIControlStateNormal] ;
//    cardb.alpha = 0.8;
//    UITapGestureRecognizer *tap = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(tapButtonCard)];
//    [cardb addGestureRecognizer:tap];
//    [self.view addSubview:cardb];
//    //------------------------------------------------------------
//
    //--------------help btn---------------------
    CGRect rectHelp ;
    rectHelp = CGRectMake(_screenWidth - 27, _screenHeight-27, 25, 25);
    UIButton *helpButt = [[UIButton alloc] initWithFrame:rectHelp];
    //[helpButt setTitle:@"GFX LAB" forState:UIControlStateNormal];
    //helpButt.backgroundColor = [UIColor redColor];
    [helpButt setImage:[UIImage imageNamed:@"qmark"] forState:UIControlStateNormal];
    helpButt.alpha = 0.8;
    UITapGestureRecognizer *helpGR = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(tapHelp)];
    [helpButt addGestureRecognizer:helpGR];
    [self.view addSubview:helpButt];
    //------------------------------------------------------------



}


#pragma mark --------------- delegate methods ---------------

- (void)endGame
{
    [self setGame:nil];
    [self saveState];
    [self.navigationController popToRootViewControllerAnimated:YES];
}

- (void)scrollViewDidZoom:(UIScrollView *)scrollView
{
    self.map.layerRoad.lineWidth = MAP_ROAD_WIDTH * (1/scrollView.zoomScale);
    self.map.layerRoadInner.lineWidth = MAP_ROAD_WIDTH/4 * (1/scrollView.zoomScale);
    self.map.layerClosedRoadBackground.lineWidth = MAP_ROAD_WIDTH * (1/scrollView.zoomScale);
    self.map.layerClosedRoadForeground.lineWidth = MAP_ROAD_WIDTH * (1/scrollView.zoomScale);

}

//-(void)scrollViewDidScroll:(UIScrollView *)scrollView
//{
//    NSLog(@"contentOffset:%@", NSStringFromCGPoint(self.boardScrollView.contentOffset));
//    NSLog(@"bounds:%@", NSStringFromCGRect(self.boardScrollView.bounds));
//    NSLog(@"contentsize:%@", NSStringFromCGSize(self.boardScrollView.contentSize));
//
//}

- (UIView *)viewForZoomingInScrollView:(UIScrollView *)scrollView
{
    return self.map;
}

#pragma mark --------------------- Sounds -----------------------
SystemSoundID  clickSound;
SystemSoundID  clickSound3;
SystemSoundID  errorSound;
SystemSoundID  dingSound;
SystemSoundID  cashSound;
SystemSoundID  swooshSound;
SystemSoundID  bellSound;
SystemSoundID  moveTruckSound1;
SystemSoundID  moveTruckSound2;
SystemSoundID  moveTruckSound3;
SystemSoundID  moveTruckSound4;
SystemSoundID  moveTruckSound5;
SystemSoundID  moveTruckSound6;
SystemSoundID  diceSound;
SystemSoundID  stampSound;
SystemSoundID  ding2Sound;
SystemSoundID  swipeSound;


-(void)viewDidDisappear:(BOOL)animated
{
    AudioServicesDisposeSystemSoundID(clickSound);
    AudioServicesDisposeSystemSoundID(clickSound3);
    AudioServicesDisposeSystemSoundID(errorSound);
    AudioServicesDisposeSystemSoundID(dingSound);
    AudioServicesDisposeSystemSoundID(cashSound);
    AudioServicesDisposeSystemSoundID(swooshSound);
    AudioServicesDisposeSystemSoundID(bellSound);
    AudioServicesDisposeSystemSoundID(moveTruckSound1);
    AudioServicesDisposeSystemSoundID(moveTruckSound2);
    AudioServicesDisposeSystemSoundID(moveTruckSound3);
    AudioServicesDisposeSystemSoundID(moveTruckSound4);
    AudioServicesDisposeSystemSoundID(moveTruckSound5);
    AudioServicesDisposeSystemSoundID(moveTruckSound6);
    AudioServicesDisposeSystemSoundID(diceSound);
    AudioServicesDisposeSystemSoundID(stampSound);
    AudioServicesDisposeSystemSoundID(ding2Sound);
    AudioServicesDisposeSystemSoundID(swipeSound);

}

-(void)viewDidAppear:(BOOL)animated
{
    //------- sound init -------
    NSString *path;
    NSURL *pathURL;

    path  = [[NSBundle mainBundle] pathForResource:@"click2" ofType:@"wav"];
    pathURL = [NSURL fileURLWithPath : path];
    AudioServicesCreateSystemSoundID((__bridge CFURLRef) pathURL, &clickSound);

    path  = [[NSBundle mainBundle] pathForResource:@"click3" ofType:@"wav"];
    pathURL = [NSURL fileURLWithPath : path];
    AudioServicesCreateSystemSoundID((__bridge CFURLRef) pathURL, &clickSound3);

    path  = [[NSBundle mainBundle] pathForResource:@"error" ofType:@"wav"];
    pathURL = [NSURL fileURLWithPath : path];
    AudioServicesCreateSystemSoundID((__bridge CFURLRef) pathURL, &errorSound);

    path  = [[NSBundle mainBundle] pathForResource:@"bell" ofType:@"wav"];
    pathURL = [NSURL fileURLWithPath : path];
    AudioServicesCreateSystemSoundID((__bridge CFURLRef) pathURL, &dingSound);

    path  = [[NSBundle mainBundle] pathForResource:@"cash" ofType:@"wav"];
    pathURL = [NSURL fileURLWithPath : path];
    AudioServicesCreateSystemSoundID((__bridge CFURLRef) pathURL, &cashSound);

    path  = [[NSBundle mainBundle] pathForResource:@"swoosh" ofType:@"wav"];
    pathURL = [NSURL fileURLWithPath : path];
    AudioServicesCreateSystemSoundID((__bridge CFURLRef) pathURL, &swooshSound);

    path  = [[NSBundle mainBundle] pathForResource:@"ding" ofType:@"wav"];
    pathURL = [NSURL fileURLWithPath : path];
    AudioServicesCreateSystemSoundID((__bridge CFURLRef) pathURL, &bellSound);

    path  = [[NSBundle mainBundle] pathForResource:@"dice" ofType:@"wav"];
    pathURL = [NSURL fileURLWithPath : path];
    AudioServicesCreateSystemSoundID((__bridge CFURLRef) pathURL, &diceSound);

    path  = [[NSBundle mainBundle] pathForResource:@"stamp" ofType:@"wav"];
    pathURL = [NSURL fileURLWithPath : path];
    AudioServicesCreateSystemSoundID((__bridge CFURLRef) pathURL, &stampSound);

    path  = [[NSBundle mainBundle] pathForResource:@"ding2" ofType:@"wav"];
    pathURL = [NSURL fileURLWithPath : path];
    AudioServicesCreateSystemSoundID((__bridge CFURLRef) pathURL, &ding2Sound);

    path  = [[NSBundle mainBundle] pathForResource:@"swipe" ofType:@"wav"];
    pathURL = [NSURL fileURLWithPath : path];
    AudioServicesCreateSystemSoundID((__bridge CFURLRef) pathURL, &swipeSound);

    path  = [[NSBundle mainBundle] pathForResource:@"truck_1" ofType:@"wav"];
    pathURL = [NSURL fileURLWithPath : path];
    AudioServicesCreateSystemSoundID((__bridge CFURLRef) pathURL, &moveTruckSound1);
    path  = [[NSBundle mainBundle] pathForResource:@"truck_2" ofType:@"wav"];
    pathURL = [NSURL fileURLWithPath : path];
    AudioServicesCreateSystemSoundID((__bridge CFURLRef) pathURL, &moveTruckSound2);
    path  = [[NSBundle mainBundle] pathForResource:@"truck_3" ofType:@"wav"];
    pathURL = [NSURL fileURLWithPath : path];
    AudioServicesCreateSystemSoundID((__bridge CFURLRef) pathURL, &moveTruckSound3);
    path  = [[NSBundle mainBundle] pathForResource:@"truck_4" ofType:@"wav"];
    pathURL = [NSURL fileURLWithPath : path];
    AudioServicesCreateSystemSoundID((__bridge CFURLRef) pathURL, &moveTruckSound4);
    path  = [[NSBundle mainBundle] pathForResource:@"truck_5" ofType:@"wav"];
    pathURL = [NSURL fileURLWithPath : path];
    AudioServicesCreateSystemSoundID((__bridge CFURLRef) pathURL, &moveTruckSound5);
    path  = [[NSBundle mainBundle] pathForResource:@"truck_6" ofType:@"wav"];
    pathURL = [NSURL fileURLWithPath : path];
    AudioServicesCreateSystemSoundID((__bridge CFURLRef) pathURL, &moveTruckSound6);
    //---------------------------
    
    [self scrollToCurrentPlayer];
}

-(void)viewDidLoad
{
    _screenWidth = self.view.bounds.size.width;
    _screenHeight = self.view.bounds.size.height;
    CGFloat swp;
    if(_screenHeight > _screenWidth)
    {
        swp = _screenWidth;
        _screenWidth = _screenHeight;
        _screenHeight = swp;
    }
    _screenCenterX = _screenWidth/2;
    _screenCenterY = _screenCenterY/2;

    [self prepareBoard];
    self.loadingLabel.hidden = YES;

    [[NSNotificationCenter defaultCenter] addObserver:self
                                             selector:@selector(receiveMovementEnded)
                                                 name:@"MovementEnded"
                                               object:nil];


}

#pragma mark --------------- gestures ---------------

- (void)tapLab
{
    //graphics lab :)

    //SPENode *n = ((SPENode*)[self.game.nodes objectForKey:IDBERLIN]) ;
    //[n closeRoad];
    //[self.map drawRoadClosedSignAtNode:n];

    //[self.game AIGetBestCombo];

}

-(void)tapHelp
{
    [self performSegueWithIdentifier:@"help" sender:nil];
}

- (void)tapInGameSettings
{
    AudioServicesPlaySystemSound(clickSound3); //#031

    if([self.confirmDialog superview])
    {
        [self.confirmDialog removeFromSuperview];
    }

    [self.view addSubview:self.dim];
    [self.confirmDialog.message setText:R_QUESTION_QUIT_GAME];
    [self.view addSubview:self.confirmDialog];

    //add recognizers to buttons
    UITapGestureRecognizer *tapYes = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(tapYesQuit)];
    [self.confirmDialog.yesButton addGestureRecognizer:tapYes];

    UITapGestureRecognizer *tapNo = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(tapNoQuit)];
    [self.confirmDialog.noButton addGestureRecognizer:tapNo];

}

- (void)tapEndButton:(UITapGestureRecognizer *)gr
{
    if(self.game.playerOnTurn.isAI && gr) return; //disable clicking when AI plays

    if(!self.game.playerOnTurn.isAI) AudioServicesPlaySystemSound(clickSound3);

    [self.logView hideMe];
    [self.map removeCityBaloon];
    [self.map removeActualRouteLayer];
    [self.map removeRouteLayer];

    //unhide offers view because it's shared
    if(self.offersView.isPutAside)
       [self.offersView togglePutAside];

    //get rid of delivered contract cards first!
    [self dismissDeliveredContracts];

    //refresh scroll view content sizes
    [self refreshContractsScrollViewContentSize:[self.game.playerOnTurn.contracts count] onBoard:[self getCurrentPlayerContractBoard]];
    [self refreshContractsScrollViewContentSize:[self.game.offeredContracts count] onBoard:self.offersView];

    //slide away contract board no matter which one it is..
    if([self getCurrentPlayerContractBoard].isVisible) //player contr. was visible
    {
        [[self getCurrentPlayerContractBoard] slideAwayInDirection:right];
    }
    else if(self.offersView.isVisible) //offered contr. was visible
    {
        [self.offersView slideAwayInDirection:right];
    }

    //..and also swap player boards
    NSUInteger pidx = 0;
    for(SPEPlayer* p in self.game.players)
    {
        if(self.game.playerOnTurn == p)
        {
            [[self getPlayerBoardForIndex:pidx] moveDownBy:[self.game.players count]];
        }
        else
        {
            [[self getPlayerBoardForIndex:pidx] moveUp];
        }
        pidx++;
    }

    if(self.game.cardsLeftInDeck == 0 && [self.game.playerOnTurn.contracts count]==0)
    {
        AudioServicesPlaySystemSound(ding2Sound);
        [SPETools showToastAlertOnView:self.view withFrame:CGRectZero withMessage:R_END_IS_NEAR justOverlay:YES isInfo:YES];
    }
    if([self.game endTurn]) //end turn returned true = > game over
    {
        [self performSegueWithIdentifier:@"gameOver" sender:nil];
        return;
    }

    //now slide in my contracts for next (now current) player by default
    [[self getCurrentPlayerContractBoard] slideInFromDirection:right];

    //update action buttons
    [UIView transitionFromView:self.actionBoardView.endTurnButton
                        toView:self.actionBoardView.rollDiceButton
                      duration:UI_TRANSITION_DURATION
                       options:UIViewAnimationOptionTransitionFlipFromLeft
                    completion:nil];

    [self unselectAllContractCardsViews];
    [self.map removeLUBaloon];

    //////add new contracts if missing
    BOOL found;
    for(SPEContract *oc in self.game.offeredContracts)
    {
        found = NO;
        for(SPEContractCardView* cv in [self getOffersCVs])
        {
            if([cv isKindOfClass:[SPEContractCardView class]])
            {
                if(cv.contract == oc)
                {
                    found = YES;
                    break;
                }
            }
        }
        if(!found)
        {
            [self drawNewContractCard:oc onBoard:self.offersView];
        }
    }

    //update 'contracts left' label
    [self.offersView.deckLabel setText:[NSString stringWithFormat:@"%lu", (unsigned long)self.game.cardsLeftInDeck]];
    [self.offersView.deckLabel setNeedsDisplay];
    //----

    //v1.1 -- penalize expired contracts
    NSMutableArray *toDelete = [NSMutableArray array];
    for(SPEContract* con in self.game.playerOnTurn.contracts)
    {
        if(con.isExpired)
        {
            [self getCVfromContract:con].isLoadCandidate = NO;
            NSInteger penalty = con.actualReward / 10;
            self.game.playerOnTurn.money -= penalty;
            [[self getCurrentPlayerBoard] setNeedsDisplay];
            [self highlightMoneyWithAmount:-penalty];
            AudioServicesPlaySystemSound(stampSound);

            //to be removed
            [toDelete addObject:con];
        }
    }
    // Remove expired
    [self.game.playerOnTurn.contracts removeObjectsInArray:toDelete];

    [self saveState];

    //locate player and show him
    [self scrollToCurrentPlayer];

    if(self.game.playerOnTurn.isAI)
    {
        self.actionBoardView.endTurnButton.enabled = NO;
        self.actionBoardView.rollDiceButton.enabled = NO;
        self.actionBoardView.endTurnButton.hidden = YES;
        self.actionBoardView.rollDiceButton.hidden = YES;

        //--------------
        [self playAI];
        //--------------

    }
    else
    {
        self.actionBoardView.endTurnButton.enabled = YES;
        self.actionBoardView.rollDiceButton.enabled = YES;
        self.actionBoardView.endTurnButton.hidden = NO;
        self.actionBoardView.rollDiceButton.hidden = NO;



        if(self.game.playerOnTurn.lastDestination) //preselect previous destination (if any)
            [self selectNode:self.game.playerOnTurn.lastDestination];
        else //just show current position balloon
            [self.map drawCityBaloonAtNode:self.game.playerOnTurn.position scrollViewContentOffset:self.boardScrollView.contentOffset];
    }
}

- (void)swapBoards
{
    if(!(!self.game.playerOnTurn.isAI || (self.inAuction && !self.game.playerOnAuctionTurn.isAI))) return;

    AudioServicesPlaySystemSound(swipeSound);

    if(self.inAuction)
    {

        if(self.offersView.isVisible)
        {
            [self.offersView slideAwayInDirection:right];
            [[self getCurrentAuctionPlayerContractBoard] slideInFromDirection:right];
        }
        else if([self getCurrentAuctionPlayerContractBoard].isVisible)
        {
            [[self getCurrentAuctionPlayerContractBoard] slideAwayInDirection:right];
            [self.offersView slideInFromDirection:right];
        }
    }
    else
    {
        if([self getCurrentPlayerContractBoard].isVisible)
        {
            [[self getCurrentPlayerContractBoard] slideAwayInDirection:right];
            [self.offersView slideInFromDirection:right];
        }
        else if(self.offersView.isVisible)
        {
            [self.offersView slideAwayInDirection:right];
            [[self getCurrentPlayerContractBoard] slideInFromDirection:right];
        }
    }

}

-(void)edgeTap
{
    //NSLog(@"edge tap");
    CGPoint currPt = self.boardScrollView.contentOffset;
    currPt.x = currPt.x + UI_HIDE_BOARD_WIDTH;
    [self scrollToCGPoint:currPt];
}

- (void)toggleBoard //:(UITapGestureRecognizer *)gr
{
    if(self.game.playerOnTurn.isAI) return; //disable clicking when AI plays

    AudioServicesPlaySystemSound(clickSound3);

    if(self.offersView.isVisible)
        [self.offersView togglePutAside];
    else
        [[self getCurrentPlayerContractBoard] togglePutAside];
}

- (void)tapNode:(UITapGestureRecognizer *)gr
{
    if(self.game.playerOnTurn.isAI) return; //disable clicking when AI plays

    AudioServicesPlaySystemSound(clickSound3);

    [self unselectAllContractCardsViews];

    if(self.inAuction)
    {

        //[self displayAlertOnMap:@"R_ALERT_IN_AUCTION"];
        [SPETools showToastAlertOnView:self.view
                             withFrame:CGRectMake(_screenWidth/2-150, _screenHeight/2, 300, 33)
                           withMessage:R_ALERT_IN_AUCTION justOverlay:YES isInfo:NO];
        return;
    }

    SPENodeView *sender = (SPENodeView *)gr.view;
    if([sender isKindOfClass:[SPENodeView class]])
    {
        [self selectNode:sender.node];
    }
}

-(void)selectNode:(SPENode*)node
{
    self.game.plannedRoute = [self.game.playerOnTurn.position findRouteTo:node];

    if([self.game.plannedRoute count]==0)
    {
        [self.map removeRouteLayer];
        [self.map drawCityBaloonAtNode:node scrollViewContentOffset:self.boardScrollView.contentOffset];
        return;
    }

    //save for next move
    self.game.playerOnTurn.lastDestination = node;

    [self.map drawRouteLayerForPath:self.game.plannedRoute
                          withColor:self.game.playerOnTurn.color];

    [self.map drawCityBaloonAtNode:node scrollViewContentOffset:self.boardScrollView.contentOffset prefix:@"→ "];
}

- (void)tapLocatePlayer:(UITapGestureRecognizer *)gr
{
    AudioServicesPlaySystemSound(clickSound3);

    SPEPlayerView *sender = (SPEPlayerView *)gr.view;
    if([sender isKindOfClass:[SPEPlayerView class]])
    {
        [self scrollToPlayer:sender.player];
    }
}

- (void)tapBuyTruck
{
    if(self.game.playerOnTurn.isAI) return; //disable clicking when AI plays

    AudioServicesPlaySystemSound(clickSound3);

    if([self.confirmDialog superview])
    {
        [self.confirmDialog removeFromSuperview];
    }

    NSString* oldTruckName;
    NSString* newTruckName;
    NSString* newTruckPrice = [SPETools getMoneyStringFromInt:[self.game getUpgradePriceFromTruckType:self.game.playerOnTurn.truckType]
                                                 withCurrency:[self.game getCurrencyCode]];;

    if(self.game.playerOnTurn.truckType == van)
    {
        oldTruckName = R_VAN_4P;
        newTruckName = R_SMALL_TRAILER_7P;
        newTruckType = truck;
    }
    else if(self.game.playerOnTurn.truckType == truck)
    {
        oldTruckName = R_SMALL_TRAILER_4P;
        newTruckName = R_LARGE_TRAILER_7P;
        newTruckType = trailer;

    }
    else return;

    [self.confirmDialog.message setText:[NSString stringWithFormat:R_QUESTION_REPLACE,oldTruckName,newTruckName,newTruckPrice]];
    [self.view addSubview:self.confirmDialog];

    //add recognizers to buttons
    UITapGestureRecognizer *tapYes = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(tapYesBuy)];
    [self.confirmDialog.yesButton addGestureRecognizer:tapYes];

    UITapGestureRecognizer *tapNo = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(tapNoBuy)];
    [self.confirmDialog.noButton addGestureRecognizer:tapNo];

}

-(void)tapYesBuy
{
    if(self.game.playerOnTurn.isAI) return; //disable clicking when AI plays

    AudioServicesPlaySystemSound(clickSound3);

    if(self.game.canReplaceTruck)
    {
        [self.game replaceTruckWithNewTruck];
        [[self getCurrentPlayerBoard] setNeedsDisplay];
        [[self getCurrentPlayerImage] updateTruckImage];
    }
    else
    {
        AudioServicesPlaySystemSound(errorSound);
        //[self displayAlertOnMap:R_ALERT_NOT_ENOUGH_MONEY];
        [SPETools showToastAlertOnView:self.view
                             withFrame:CGRectMake(_screenWidth/2-150, _screenHeight/2, 300, 33)
                           withMessage:R_ALERT_NOT_ENOUGH_MONEY justOverlay:YES isInfo:NO];
    }
    [self.confirmDialog removeFromSuperview];
}

-(void)tapNoBuy
{
    if(self.game.playerOnTurn.isAI) return; //disable clicking when AI plays

    AudioServicesPlaySystemSound(clickSound3);

    [self.confirmDialog removeFromSuperview];
}

-(void)tapYesQuit
{
    AudioServicesPlaySystemSound(clickSound3);
    [self endGame];
}

-(void)tapNoQuit
{
    AudioServicesPlaySystemSound(clickSound3);
    [self.dim removeFromSuperview];
    [self.confirmDialog removeFromSuperview];
}

- (void)tapDice:(UITapGestureRecognizer *)gr
{
    if(self.game.playerOnTurn.isAI && gr) return; //disable clicking when AI plays

    if(!self.game.playerOnTurn.isAI) AudioServicesPlaySystemSound(clickSound3);

    //AudioServicesPlaySystemSound(diceSound); //#029

    [self scrollToPlayerIfOutOfSight];

    [self.map removeCityBaloon]; //#014 fix

    if([self.game.plannedRoute count]==0)
    {
        AudioServicesPlaySystemSound(errorSound);
        //[SPETools showToastAlertOnView:self.actionBoardView.rollDiceButton withMessage:R_ALERT_SELECT_DESTINATION];
        [SPETools showToastAlertOnView:self.view
                             withFrame:CGRectMake(self.view.frame.size.width/2-150, self.view.frame.size.height/2, 300, 33)
                           withMessage:R_ALERT_SELECT_DESTINATION justOverlay:YES isInfo:NO];
        return;
    }
    //---force swap contract panels [offered <--> my]
    if(self.offersView.isVisible)
    {
        [self.offersView slideAwayInDirection:right];
        [[self getCurrentPlayerContractBoard] slideInFromDirection:right];
    }

    //---handle action buttons
    [UIView transitionFromView:self.actionBoardView.rollDiceButton
                        toView:self.actionBoardView.endTurnButton
                      duration:UI_TRANSITION_DURATION
                       options:UIViewAnimationOptionTransitionFlipFromLeft
                    completion:nil];

    [self unselectAllContractCardsViews];

    //---movement
    [self.game rollDice];

    [self.map drawRouteLayerForPath:self.game.plannedRoute
                          withColor:self.game.playerOnTurn.color
                      forActualPath:self.game.actualRoute];

    if(GE_NUMBER_OF_DICE == 1 && !self.game.usedBonusDice)
    {
        int d1 = [((NSNumber*)[self.game.rolledDice objectAtIndex:0]) intValue];
        [self.map drawDiceAtNode:self.game.playerOnTurn.position withNumber:d1];
        
    }
    else if(GE_NUMBER_OF_DICE == 2 || self.game.usedBonusDice)
    {
        int d1 = [((NSNumber*)[self.game.rolledDice objectAtIndex:0]) intValue];
        int d2 = [((NSNumber*)[self.game.rolledDice objectAtIndex:1]) intValue];
        [self.map drawDoubleDiceAtNode:self.game.playerOnTurn.position withNumber1:d1 withNumber2:d2];
    }
    //

    [self.map movePlayerAlongPath:self.game.actualRoute
                   forPlayerIndex:(int)[self.game.players indexOfObject:self.game.playerOnTurn]];

    switch ([self.game.actualRoute count] -1)
    {
        case 1:
            AudioServicesPlaySystemSound(moveTruckSound1);
            break;
        case 2:
            AudioServicesPlaySystemSound(moveTruckSound2);
            break;
        case 3:
            AudioServicesPlaySystemSound(moveTruckSound3);
            break;
        case 4:
            AudioServicesPlaySystemSound(moveTruckSound4);
            break;
        case 5:
            AudioServicesPlaySystemSound(moveTruckSound5);
            break;
        case 6:
            AudioServicesPlaySystemSound(moveTruckSound6);
            break;
        default:
            AudioServicesPlaySystemSound(moveTruckSound6);

    }
    //-------------------------------------------------------
    NSArray *settled = [self.game resolveResult];
    //-------------------------------------------------------

    self.candidatesToLoad = [settled objectAtIndex:1]; //loadable
    self.candidatesToUnload = [settled objectAtIndex:0]; //unloaded

    //---post-movement: iterate cardviews and update them
    

    for(SPEContractCardView* cv in [self getCurrentPlayerCVs])
    {
        if([cv isKindOfClass:[SPEContractCardView class]])
        {
            if([self.candidatesToLoad containsObject:cv.contract])
            {
                cv.isLoadCandidate = YES;
                [cv setNeedsDisplay];
                [self scrollToCardView:cv onBoard:[self getCurrentPlayerContractBoard]];
                [self scrollToNode:cv.contract.fromNode];
                if([self getCurrentPlayerContractBoard].isPutAside)
                    [[self getCurrentPlayerContractBoard] togglePutAside];
            }
            else
            {
                cv.isLoadCandidate = NO;
                [cv setNeedsDisplay];
            }
        }
    }

    for(SPEContractCardView* cv in [self getCurrentPlayerCVs])
    {
        if([cv isKindOfClass:[SPEContractCardView class]])
        {

            if([self.candidatesToUnload containsObject:cv.contract])
            {
                cv.isUnLoadCandidate = YES;
                [cv setNeedsDisplay];
                [self scrollToCardView:cv onBoard:[self getCurrentPlayerContractBoard]];
                [self scrollToNode:cv.contract.toNode];
                if([self getCurrentPlayerContractBoard].isPutAside)
                    [[self getCurrentPlayerContractBoard] togglePutAside];
            }
            else
            {
                cv.isUnLoadCandidate = NO;
                [cv setNeedsDisplay];
            }
        }
    }

    [self displayBaloon];

    if(self.game.closedRoad) //set by game engine
    {
        //redraw everytime (if set)
        [self.map drawRoadClosedSignAtNode:self.game.closedRoad];
        [self.map drawLinesLayer];
        self.map.layerRoad.lineWidth = MAP_ROAD_WIDTH * (1/self.boardScrollView.zoomScale);
        self.map.layerClosedRoadBackground.lineWidth = MAP_ROAD_WIDTH * (1/self.boardScrollView.zoomScale);
        self.map.layerClosedRoadForeground.lineWidth = MAP_ROAD_WIDTH * (1/self.boardScrollView.zoomScale);
    }

    if(![self.game.roadJustClosedNear isEqualToString:@""])
    {
        //only when road closure just happened..
        AudioServicesPlaySystemSound(ding2Sound);

        [self.logView showMe];
        [self.logView showMessage:[NSString stringWithFormat:R_ALERT_ROAD_CLOSED_NEAR, self.game.roadJustClosedNear]];
        [self.map animateRoadClosedSign];
    }

    if(self.game.usedBonusDice)
    {
        AudioServicesPlaySystemSound(diceSound);

        ///[self.logView showMe];
        //[self.logView showMessage:[NSString stringWithFormat:R_BONUS_DIE, self.game.roadJustClosedNear]];
    }

    self.game.plannedRoute = nil;


}

#pragma mark -------------- Auction -----------------------
-(void)performAuctionOnCard:(SPEContractCardView*)cv
{
    self.actionBoardView.hidden = YES;
    self.auctionBidCount = 0;
    self.inAuction = YES;
    cv.inAuction = YES;
    cv.backgroundColor = self.game.playerOnTurn.color;

    [self selectContractCardView:cv];

    [self.auctionView startAuctionOnContract:cv];

    [self.auctionView slideInFromDirection:left];

    [self.playerInfo1 slideAwayInDirection:left];
    [self.playerInfo2 slideAwayInDirection:left];
    [self.playerInfo3 slideAwayInDirection:left];
    [self.playerInfo4 slideAwayInDirection:left];
}

- (void)tapBid:(UITapGestureRecognizer *)gr
{
    AudioServicesPlaySystemSound(clickSound3);

    UIButton *sender = (UIButton*)gr.view;
    [self tapBidAction:sender];
}

-(void)tapBidAction:(UIButton*)sender
{
    if(!self.auctionView.firstBid)
        self.auctionView.cv.contract.actualReward = [self.auctionView getNextBidValue];
    else
        self.auctionView.firstBid = NO;

    if([self auctionEnds]) return;

    if(self.auctionView.cv.contract.actualReward == 0)
    {
        [self endAuction];
    }
    else
    {
        self.auctionBidCount++;

        if(!self.offersView.isVisible)
            [self swapBoards];
        [self scrollToCardView:self.auctionView.cv onBoard:self.offersView];
        [self selectContractCardView:self.auctionView.cv];

        [sender setTitle:[NSString stringWithFormat:R_PLACED_BID, [SPETools getMoneyStringFromInt:self.auctionView.cv.contract.actualReward isAuction:YES withCurrency:[self.game getCurrencyCode]]]
                forState:UIControlStateDisabled];

        [self.auctionView nextPlayer];

        [self.auctionView.cv setBackgroundColor:self.game.playerOnAuctionTurn.color];

        if(self.game.playerOnAuctionTurn.isAI)
        {

            [self AIDecideAuction];
        }
    }
}

- (void)tapPass:(UITapGestureRecognizer *)gr
{
    AudioServicesPlaySystemSound(clickSound3);

    if(self.auctionView.firstBid)
    {
        [self dismissAuction];
        return;
    }
    UIButton* sender = (UIButton*)gr.view;
    [self tapPassAction:sender];
}

- (void)tapPassAction:(UIButton *)sender
{
    if(!self.offersView.isVisible)
        [self swapBoards];
    [self scrollToCardView:self.auctionView.cv onBoard:self.offersView];
    [self selectContractCardView:self.auctionView.cv];

    //------ dim passed player----
    UIView* playerView = [sender superview];
    [playerView setAlpha:0.5];
    for(UIView* sv in [playerView subviews])
    {
        [sv removeFromSuperview];
    }
    UILabel *passLabel = [[UILabel alloc] initWithFrame:CGRectMake(0, 0, playerView.bounds.size.width, playerView.bounds.size.height)];
    passLabel.text = R_NOT_INTERESTED;
    passLabel.font = UI_AUCTION_BUTTON_FONT;
    passLabel.textAlignment = NSTextAlignmentCenter;
    [playerView addSubview:passLabel];
    //--------------------------

    SPEPlayer* currPlayer = self.game.playerOnAuctionTurn;

    [self.auctionView nextPlayer];

    [self.auctionView.cv setBackgroundColor:self.game.playerOnAuctionTurn.color];
    [self.auctionView.playersInAuction removeObject:currPlayer];

//    if([self.auctionView.playersInAuction count] == 1) //auction end
//    {
//        //----------- display winner message -------------
//        currPlayer = self.game.playerOnAuctionTurn; //passed to this palyer who is actually a winner!
//        UIView *winnerView = [self.auctionView.playerViews objectAtIndex: [self.game.players indexOfObject:currPlayer]];
//        for(UIView* sv in [winnerView subviews])
//        {
//            [sv removeFromSuperview];
//        }
//        UILabel *winLabel = [[UILabel alloc] initWithFrame:CGRectMake(0, 0, winnerView.bounds.size.width, winnerView.bounds.size.height)];
//        winLabel.text = R_AUCTION_WINNER;
//        winLabel.font = UI_AUCTION_BUTTON_FONT;
//        winLabel.textAlignment = NSTextAlignmentCenter;
//        [winnerView addSubview:winLabel];
//        //-------------------------------------------------
//
//        [self performSelector:@selector(endAuction) withObject:nil afterDelay:UI_END_AUCTION_DELAY];
//    }
    if([self auctionEnds]) return;

    if(self.game.playerOnAuctionTurn.isAI)
    {
        [self AIDecideAuction];
    }
}

-(BOOL)auctionEnds
{
    if([self.auctionView.playersInAuction count] == 1) //auction end
    {
        //----------- display winner message -------------
        SPEPlayer* currPlayer = self.game.playerOnAuctionTurn; //passed to this palyer who is actually a winner!
        UIView *winnerView = [self.auctionView.playerViews objectAtIndex: [self.game.players indexOfObject:currPlayer]];
        for(UIView* sv in [winnerView subviews])
        {
            [sv removeFromSuperview];
        }
        UILabel *winLabel = [[UILabel alloc] initWithFrame:CGRectMake(0, 0, winnerView.bounds.size.width, winnerView.bounds.size.height)];
        winLabel.text = R_AUCTION_WINNER;
        winLabel.font = UI_AUCTION_BUTTON_FONT;
        winLabel.textAlignment = NSTextAlignmentCenter;
        [winnerView addSubview:winLabel];
        //-------------------------------------------------

        [self performSelector:@selector(endAuction) withObject:nil afterDelay:UI_END_AUCTION_DELAY];
        return YES;
    }
    else return NO;


}

-(void)dismissAuction
{
    self.actionBoardView.hidden = NO;
    self.inAuction = NO;
    self.auctionView.cv.inAuction = NO;
    self.auctionView.cv.backgroundColor = [UIColor whiteColor];

    [self.auctionView slideAwayInDirection:left];

    [self.playerInfo1 slideInFromDirection:left];
    [self.playerInfo2 slideInFromDirection:left];
    [self.playerInfo3 slideInFromDirection:left];
    [self.playerInfo4 slideInFromDirection:left];
}

-(void)endAuction
{
    [self dismissAuction];
    [self acquireContractCard:self.auctionView.cv byPlayer:[self.game.players indexOfObject:self.game.playerOnAuctionTurn]];
}

-(void)AIDecideAuction
{

    if([self.auctionView.playersInAuction count] > 1)
    {
        //get ai button
        NSUInteger idx = [self.game.players indexOfObject:self.game.playerOnAuctionTurn];
        UIButton *btnBid = [self.auctionView.playerBidButtons objectAtIndex:idx];
        UIButton *btnPass = [self.auctionView.playerPassButtons objectAtIndex:idx];

        NSInteger rewardBeforeDecision = self.auctionView.cv.contract.actualReward;
        self.auctionView.cv.contract.actualReward = [self.auctionView getNextBidValue];
        NSArray* best = [self.game AIGetBestComboWithForce:YES forPlayer:self.game.playerOnAuctionTurn];
        self.auctionView.cv.contract.actualReward = rewardBeforeDecision;

        if(([self.auctionView getNextBidValue]!=0 && [best containsObject:self.auctionView.cv.contract]) ||
            self.auctionView.firstBid ||
            (self.auctionBidCount <= 2 && arc4random_uniform(2)==0)) // intervene ALWAYS with 50% chance on first spot, then think ("juicing")
        {
            //intervene!
            [self performSelector:@selector(tapBidAction:) withObject:btnBid afterDelay:UI_BID_AUCTION_DELAY];
        }
        else
        {
            //pass
            [self performSelector:@selector(tapPassAction:) withObject:btnPass afterDelay:UI_PASS_AUCTION_DELAY];
        }
    }
}

#pragma mark ----------- play AI ----------
-(void)playAI
{
    //[self.logView showMeAfterDelay:1.5];
    //[self.logView showMessage:[NSString stringWithFormat:R_MSG_AI_IS_THINKING, self.game.playerOnTurn.name]];

    self.AIDelay = 0.0;
    self.AIInAuction = NO;

    //upgrade truck? 50% chance of upgrading, threshold applied

//#warning tuning strategy, remove "hans" later
    if(/*[self.game.playerOnTurn.name isEqualToString:@"Jack"] &&*/
       self.game.canReplaceTruck &&
       /*arc4random_uniform(2) == 0 &&*/
       self.game.cardsLeftInDeck >= (GE_AI_UPGRADE_THRESHHOLD*[self.game.players count]))
    {
        [self.game replaceTruckWithNewTruck];
        [[self getCurrentPlayerBoard] setNeedsDisplay];
        [[self getCurrentPlayerImage] updateTruckImage];

        [self.logView showMe];
        [self.logView showMessage:[NSString stringWithFormat:R_ALERT_AI_UPGRADED_VEHICLE, self.game.playerOnTurn.name]];
    }

    [self AIExecuteShopping];
}

-(NSArray*)getShoppingQueueWithForce:(BOOL)force
{
    NSMutableArray *ret = [[NSMutableArray alloc] init];
    NSArray* bestCombo = [self.game AIGetBestComboWithForce:force forPlayer:self.game.playerOnTurn];

    if(bestCombo)
    {
        for(SPEContract* contract in bestCombo)
        {
            if(![self.game.playerOnTurn.contracts containsObject:contract])
                [ret addObject:contract];
        }
    }

    return [ret copy];
}

-(void)AIExecuteShopping
{
    //-----------shopping part --------------
    self.AIDelay = 0.0;

    dispatch_async( dispatch_get_global_queue(DISPATCH_QUEUE_PRIORITY_DEFAULT, 0), ^{

        self.AIShoppingQueue = [self getShoppingQueueWithForce:self.AIInAuction];

        dispatch_async( dispatch_get_main_queue(), ^{

            //NSLog(@"inside AIExecuteShopping: AIShoppingQueue = %@", self.AIShoppingQueue);

            if([self.game.playerOnTurn.contracts count] == GE_MAX_ACQ_CONTRACTS)
            {
                NSLog(@"GE_MAX_ACQ_CONTRACTS reached, emptying shopping queue...");
                self.AIShoppingQueue = nil;
            }

            if ([self.AIShoppingQueue count] != 0)
            {
                self.AIInAuction = YES;

                SPEContract* contract = [self.AIShoppingQueue firstObject];
                if(![self.game.playerOnTurn.contracts containsObject:contract])
                {
                    //show offers board
                    self.AIDelay += UI_AI_DELAY_INCREMENT;
                    [self performSelector:@selector(AIShoppingPart1) withObject:nil afterDelay:self.AIDelay];

                    //hilight
                    self.AIDelay += UI_AI_DELAY_INCREMENT;
                    [self performSelector:@selector(AIShoppingPart2:) withObject:contract afterDelay:self.AIDelay];

                    //acquire
                    self.AIDelay += UI_AI_DELAY_INCREMENT;
                    [self performSelector:@selector(AIShoppingPart3:) withObject:contract afterDelay:self.AIDelay];
                }
            }
            else
            {
                [self AIExecuteMovement];
            }

        });

    });



}

-(void)AIExecuteMovement
{

    //-------------movement part------------------
    //select target node
    self.AIDelay += UI_AI_DELAY_INCREMENT;
    [self performSelector:@selector(AIMovementPart1) withObject:nil afterDelay:self.AIDelay];

    //roll dice
    self.AIDelay += UI_AI_DELAY_INCREMENT;
    [self performSelector:@selector(tapDice:) withObject:nil afterDelay:self.AIDelay];

    //load/unload
    self.AIDelay += UI_AI_DELAY_INCREMENT;
    [self performSelector:@selector(AIPostMovementPart1) withObject:nil afterDelay:self.AIDelay];

    //end turn
    self.AIDelay += UI_AI_DELAY_INCREMENT;
    [self performSelector:@selector(tapEndButton:) withObject:nil afterDelay:self.AIDelay +1.0];

}



-(void)AIShoppingPart1
{
    if(!self.offersView.isVisible)
    {
        [[self getCurrentPlayerContractBoard] slideAwayInDirection:right];
        [self.offersView slideInFromDirection:right];
    }
}
-(void)AIShoppingPart2:(SPEContract*)contract
{
    if([self.game canAcquireContractByPlayer:self.game.playerOnTurn contract:contract error:nil])
    {
        SPEContractCardView* cv = [self getCVfromContract:contract];
        [cv setSelected:YES];
        [self scrollToCardView:cv onBoard:self.offersView];
        [cv setBackgroundColor:self.game.playerOnTurn.color];
        [cv setNeedsDisplay];
    }
}
-(void)AIShoppingPart3:(SPEContract*)contract
{
    if([self.game canAcquireContractByPlayer:self.game.playerOnTurn contract:contract error:nil])
    {
        if(self.game.useAuction)
        {
            self.AIDelay = 0.0;
            //[self performSegueWithIdentifier:@"auction" sender:[self getCVfromContract:contract]];
            [self performAuctionOnCard:[self getCVfromContract:contract]];
            //autobid first turn
            NSUInteger idx = [self.game.players indexOfObject:self.game.playerOnAuctionTurn];
            UIButton *btnBid = [self.auctionView.playerBidButtons objectAtIndex:idx];
            [self performSelector:@selector(tapBidAction:) withObject:btnBid afterDelay:1.5];

        }
        else
        {
            [self acquireContractCard:[self getCVfromContract:contract] byPlayer:[self.game.players indexOfObject:self.game.playerOnTurn]];
        }

    }
}



-(void)AIMovementPart1
{
    //NSLog(@"AI: AIMovementPart1, GET DESTINATION");
    //NSLog(@"Owned contracts: %@", self.game.playerOnTurn.contracts);

    //check loadable contracts
    for(SPEContract* c in self.game.playerOnTurn.contracts)
    {
        if(self.game.playerOnTurn.position == c.fromNode)
        {
            if([self.game canLoadContract:c])
            {
                [self.game loadContract:c];
                [[self getCurrentPlayerBoard] setNeedsDisplay];
            }
        }
    }

    SPENode* gotoNode = [self.game AIGetDestination];

    //avoid nonsense target by selecting a prague node :)
    //for example, AI wants to go to node where he currently stands or hasnt got any contracts..
    if(!gotoNode || gotoNode == self.game.playerOnTurn.position)
    {
        //NSLog(@"!!!!!!!no destination!!!!!!!! just traveling around..");
        gotoNode = [self.game getRandomCityWithoutPlayer];
    }

    //NSLog(@"AI: go to node:%@", gotoNode.name);

    self.game.plannedRoute = [self.game.playerOnTurn.position findRouteTo:gotoNode];

    [self.map drawRouteLayerForPath:self.game.plannedRoute
                          withColor:self.game.playerOnTurn.color];
        

}

-(void)AIPostMovementPart1
{
    //unload first
    for(SPEContractCardView *cv in [self getCurrentPlayerCVs])
    {
        if([cv isKindOfClass:[SPEContractCardView class]])
        {
            if(cv.isUnLoadCandidate)
            {
                [self.game unloadContract:cv.contract];
                cv.isUnLoadCandidate = NO;
                [[self getCurrentPlayerBoard] setNeedsDisplay];
                [self highlightMoneyWithAmount:cv.contract.actualReward];
                AudioServicesPlaySystemSound(cashSound);

                [self.candidatesToUnload removeObject:cv.contract];
                [self displayBaloon];
                
                [cv setNeedsDisplay];
                AudioServicesPlaySystemSound(stampSound);
            }
        }
    }

    //now load
    for(SPEContractCardView *cv in [self getCurrentPlayerCVs])
    {
        if([cv isKindOfClass:[SPEContractCardView class]])
        {
            if(cv.isLoadCandidate)
            {
                if([self.game canLoadContract:cv.contract])
                {
                    [self.game loadContract:cv.contract];
                    cv.isLoadCandidate = NO;
                    [[self getCurrentPlayerBoard] setNeedsDisplay];

                    [self.candidatesToLoad removeObject:cv.contract];
                    [self displayBaloon];
                    AudioServicesPlaySystemSound(stampSound);
                }

                [cv setNeedsDisplay];
            }
        }
    }
}


-(SPEContractCardView*)getCVfromContract:(SPEContract*)contract
{

    for(SPEContractCardView* cv in [self getOffersCVs])
    {
        if([cv isKindOfClass:[SPEContractCardView class]])
        {
            if(cv.contract == contract)
            {
                return cv;
            }
        }
    }

    for(SPEContractCardView* cv in [self getCurrentPlayerCVs])
    {
        if([cv isKindOfClass:[SPEContractCardView class]])
        {
            if(cv.contract == contract)
            {
                return cv;
            }
        }
    }

    return nil;
}

#pragma mark ----------- utility ----------
BOOL isiPhone()
{
    return (UI_USER_INTERFACE_IDIOM() != UIUserInterfaceIdiomPad);
}



-(void)receiveMovementEnded
{
    //NSLog(@"receiveMovementEnded");
    //[self scrollToCurrentPlayer];

    [self scrollToPlayerIfOutOfSight];
}


-(void)refreshContractsScrollViewContentSize:(NSUInteger)numberOfCards onBoard:(SPEContractBoardView*)targetBoard
{
    if(isiPhone())
    {
        //NSLog(@"current content size=%@", NSStringFromCGSize(targetBoard.contentScrollView.contentSize));

        targetBoard.contentScrollView.contentSize = CGSizeMake(
                                                               targetBoard.contentScrollView.contentSize.width,
                                                               UI_CONTRACT_CARD_HEIGHT*(numberOfCards)+UI_CONTRACT_CARD_PADDING*2*(numberOfCards) +UI_CONTRACT_CARD_HEIGHT/2 /*padding*/
                                                               );

        //NSLog(@"new content size=%@", NSStringFromCGSize(targetBoard.contentScrollView.contentSize));
    }
}

-(void)scrollToPlayerIfOutOfSight
{
    CGFloat zs = self.boardScrollView.zoomScale;
    if(self.game.playerOnTurn.position.xCoord*zs < self.boardScrollView.contentOffset.x ||
       self.game.playerOnTurn.position.yCoord*zs < self.boardScrollView.contentOffset.y ||
       self.game.playerOnTurn.position.xCoord*zs > (self.boardScrollView.contentOffset.x+self.boardScrollView.frame.size.width) ||
       self.game.playerOnTurn.position.yCoord*zs > (self.boardScrollView.contentOffset.y+self.boardScrollView.frame.size.height))
    {
        [self scrollToCurrentPlayer];
    }
}

-(void)scrollToCardView:(SPEContractCardView*)cv onBoard:(SPEContractBoardView*)board
{
    if(isiPhone()) //if on iphone, scroll to currently selected card..
    {
        //NSLog(@"card frame.origin=%@",NSStringFromCGPoint(cv.frame.origin));
        //NSLog(@"contract scrollview curr contentoffset=%@", NSStringFromCGPoint([self getCurrentPlayerContractBoard].scrollView.contentOffset));
        CGFloat newY = cv.frame.origin.y - self.offersView.bounds.size.height/2 + 55.0;
        if(newY < 0) newY = 0;
        [board.contentScrollView setContentOffset:CGPointMake(0.0, newY) animated:YES];
    }
}

-(void)scrollToCurrentPlayer
{
    [self scrollToPlayer:self.game.playerOnTurn];
}

-(void)scrollToPlayer:(SPEPlayer*)player
{
    [self scrollToNode:player.position];
}

-(void)scrollToNode:(SPENode*)node
{
    CGFloat zs = self.boardScrollView.zoomScale;
    CGFloat newX = node.xCoord*zs  - (_screenWidth/2);
    CGFloat newY = node.yCoord*zs  - (_screenHeight/2);;
    CGPoint nodePt = CGPointMake(newX, newY);
    [self scrollToCGPoint:nodePt];
    }

-(void)scrollToCGPoint:(CGPoint)point
{
    if(point.x <0) point.x=0;
    if(point.x > self.boardScrollView.contentSize.width - _screenWidth) point.x = self.boardScrollView.contentSize.width - _screenWidth;
    if(point.y <0) point.y=0;
    if(point.y > self.boardScrollView.contentSize.height - _screenHeight) point.y = self.boardScrollView.contentSize.height - _screenHeight;

    [self.boardScrollView setContentOffset:point animated:YES];

}

- (NSArray*)getCurrentPlayerCVs
{
    return isiPhone()? [[self getCurrentPlayerContractBoard].contentScrollView subviews]:[[self getCurrentPlayerContractBoard].contentView subviews];
}

- (NSArray*)getCurrentAuctionPlayerCVs
{
    return isiPhone()?
    [[self getCurrentAuctionPlayerContractBoard].contentScrollView subviews]
    :
    [[self getCurrentAuctionPlayerContractBoard].contentView subviews];
}


- (NSArray*)getOffersCVs
{
    return isiPhone()? [self.offersView.contentScrollView subviews]:[self.offersView.contentView subviews];
}

-(void)highlightMoneyWithAmount:(NSInteger)amount
{
    UILabel* hilite = [[UILabel alloc] initWithFrame:CGRectMake(0, 0, 500, 500)];
    [hilite setCenter:CGPointMake(self.game.playerOnTurn.position.xCoord, self.game.playerOnTurn.position.yCoord - 135.0)];


    [hilite setFont:UI_BALOON_MESSAGE_FONT];
    [hilite setTextColor:amount<0?[UIColor redColor]:[UIColor whiteColor]];
    [hilite setText:[NSString stringWithFormat:@"%@%@", amount<0?@"-":@"+", [SPETools getMoneyStringFromInt:amount withCurrency:[self.game getCurrencyCode]]]];
    [hilite setTextAlignment:NSTextAlignmentCenter];
    hilite.shadowColor = amount<0?[UIColor whiteColor]:[UIColor blackColor];
    hilite.shadowOffset = CGSizeMake(0, -3.0);

    [self.map addSubview:hilite];

    [UIView animateWithDuration:UI_HILITE_REWARD_DURATION
                     animations:^{
                         hilite.alpha = 0.0;
                         hilite.transform = CGAffineTransformMakeScale(5,5);
                     }
                     completion:nil];

}

-(void)dismissDeliveredContracts
{
    //get rid of delivered contract cards first!
    for(SPEContractCardView* cv in [self getCurrentPlayerCVs])
    {
        if([cv isKindOfClass:[SPEContractCardView class]])
        {
            if(cv.contract.isDelivered || cv.contract.isExpired)
                [self removeContractCardView:cv fromBoard:[self getCurrentPlayerContractBoard]];
        }
    }
}

-(void)saveState
{
    [SPETools saveGame:self.game];
}

-(void)prepareForSegue:(UIStoryboardSegue *)segue sender:(id)sender
{
    if([segue.destinationViewController isKindOfClass:[SPEGameOverViewController class]])
    {
        SPEGameOverViewController *govc = (SPEGameOverViewController*)segue.destinationViewController;
        govc.game = self.game;
        govc.delegate = self;
    }
    else if([segue.destinationViewController isKindOfClass:[SPESettingsViewController class]])
    {
        SPESettingsViewController *svc = (SPESettingsViewController*)segue.destinationViewController;
        svc.game = self.game;
        svc.delegate = self;
    }
//    else if([segue.destinationViewController isKindOfClass:[SPEAuctionViewController class]])
//    {
//        SPEAuctionViewController *sac = (SPEAuctionViewController*)segue.destinationViewController;
//        sac.game = self.game;
//        sac.contractView = sender;
//        sac.delegate = self;
//    }
}

-(void)displayAlertOnMap:(NSString*)message
{
    AudioServicesPlaySystemSound(errorSound);
    [SPETools showToastAlertOnView:self.view
                         withFrame:CGRectMake(self.view.center.x-300, self.view.center.y, 300, 50)
                       withMessage:message
                       justOverlay:YES
                            isInfo:NO];

}
-(void)displayBaloon
{
    if([self.candidatesToLoad count] > 0 || [self.candidatesToUnload count] > 0) //----draw baloon if necessary
    {
        if (!self.game.playerOnTurn.isAI) AudioServicesPlaySystemSound(bellSound);

        NSMutableString *msg = [[NSMutableString alloc] init];
        if([self.candidatesToLoad count] > 0)
        {
            [msg appendFormat:R_MSG_X_TO_LOAD, (unsigned long)[self.candidatesToLoad count] ];
            if([self.candidatesToUnload count] > 0)
                [msg appendString:@"\n"];
        }
        if([self.candidatesToUnload count] > 0)
        {
            [msg appendFormat:R_MSG_X_TO_UNLOAD, (unsigned long)[self.candidatesToUnload count] ];
        }

        [self.map drawLUBaloonAtNode:self.game.playerOnTurn.position withText:[msg copy]];
    }
    else
    {
        [self.map removeLUBaloon];
    }

}

#pragma mark --------------- Board ---------------

- (SPEMyContractsView *)getCurrentAuctionPlayerContractBoard
{
    return [self getPlayerContractBoardForIndex:(int)[self.game.players indexOfObject:self.game.playerOnAuctionTurn]];
}

- (SPEMyContractsView *)getCurrentPlayerContractBoard
{
    return [self getPlayerContractBoardForIndex:(int)[self.game.players indexOfObject:self.game.playerOnTurn]];
}

- (SPEMyContractsView *)getPlayerContractBoardForIndex:(NSUInteger)index
{
    switch(index)
    {
        case 0:
            return self.myContractsView1;
            break;
        case 1:
            return self.myContractsView2;
            break;
        case 2:
            return self.myContractsView3;
            break;
        case 3:
            return self.myContractsView4;
            break;
        default:
            return nil;
    }
}
- (SPEPlayerView *)getCurrentPlayerBoard
{
    return [self getPlayerBoardForIndex:(int)[self.game.players indexOfObject:self.game.playerOnTurn]];
}




- (SPEPlayerView *)getPlayerBoardForIndex:(NSUInteger)index
{
    switch(index)
    {
        case 0:
            return self.playerInfo1;
            break;
        case 1:
            return self.playerInfo2;
            break;
        case 2:
            return self.playerInfo3;
            break;
        case 3:
            return self.playerInfo4;
            break;
        default:
            return nil;
    }
}

- (SPEPlayerLayer *)getCurrentPlayerImage
{
    return [self getPlayerImageForIndex:(int)[self.game.players indexOfObject:self.game.playerOnTurn]];
}
- (SPEPlayerLayer *)getPlayerImageForIndex:(NSUInteger)index
{
    switch(index)
    {
        case 0:
            return self.map.layerPlayer1;
            break;
        case 1:
            return self.map.layerPlayer2;
            break;
        case 2:
            return self.map.layerPlayer3;
            break;
        case 3:
            return self.map.layerPlayer4;
            break;
        default:
            return nil;
    }
}

#pragma mark ------------ Card UI actions ---------------

- (void)tapButtonCard //debugging purpose
{
    SPEContract *newContract = [self.game newRandomContract];
    if(newContract)
    {
        newContract.fromNode = [self.game.nodes valueForKey:IDAMSTERDAM];
        newContract.toNode = [self.game.nodes valueForKey:IDSTOCKHOLM];
        [self.game.offeredContracts addObject:newContract];
        [self drawNewContractCard:newContract onBoard:self.offersView];
    }
    else
    {
        [SPETools showToastAlertOnView:self.view withMessage:@"!!no more contracts allowed, game limit reached!!"];
    }
}

- (void)tapLoadButton:(UITapGestureRecognizer *)rec
{
    if(self.game.playerOnTurn.isAI) return; //disable clicking when AI plays

    UIButton* loadButton = (UIButton*)rec.view;
    SPEContractCardView* cv = (SPEContractCardView*)loadButton.superview;

    if([self.game canLoadContract:cv.contract])
    {
        AudioServicesPlaySystemSound(stampSound);
        [self.game loadContract:cv.contract];
        cv.isLoadCandidate = NO;
        [[self getCurrentPlayerBoard] setNeedsDisplay];

        [self.candidatesToLoad removeObject:cv.contract];
        [self displayBaloon];
    }
    else
    {
        //alert
        AudioServicesPlaySystemSound(errorSound);
        [SPETools showToastAlertOnView:cv withMessage:R_ALERT_TOO_MUCH_CARGO];
    }
    [cv setNeedsDisplay];
}

- (void)tapUnLoadButton:(UITapGestureRecognizer *)rec
{
    if(self.game.playerOnTurn.isAI) return; //disable clicking when AI plays

    AudioServicesPlaySystemSound(stampSound);

    UIButton* unloadButton = (UIButton*)rec.view;
    SPEContractCardView* cv = (SPEContractCardView*)unloadButton.superview;

    [self.game unloadContract:cv.contract];

    cv.isUnLoadCandidate = NO;
    [[self getCurrentPlayerBoard] setNeedsDisplay];
    [self highlightMoneyWithAmount:cv.contract.actualReward];
    AudioServicesPlaySystemSound(cashSound);

    [self.candidatesToUnload removeObject:cv.contract];
    [self displayBaloon];

    [cv setNeedsDisplay];
}

- (void)tapAuctionButton:(UITapGestureRecognizer *)rec
{
    if(self.game.playerOnTurn.isAI) return; //disable clicking when AI plays

    AudioServicesPlaySystemSound(clickSound3);

    if(self.inAuction)
    {
        [SPETools showToastAlertOnView:self.view
                             withFrame:CGRectMake(_screenWidth/2-150, _screenHeight/2, 300, 33)
                           withMessage:R_ALERT_IN_AUCTION justOverlay:YES isInfo:NO];
        return;
    }

    UIButton* btn = (UIButton*)rec.view;
    SPEContractCardView* cv = (SPEContractCardView*)btn.superview;

    NSString* err;
    if([self.game canAcquireContractByPlayer:self.game.playerOnTurn contract:cv.contract error:&err])
    {

        if(self.game.useAuction)
        {
            [self performAuctionOnCard:cv];
        }
        else
        {
            [self acquireContractCard:cv
                             byPlayer:[self.game.players indexOfObject:self.game.playerOnTurn]];
        }
    }
    else
    {
        AudioServicesPlaySystemSound(errorSound);
        [SPETools showToastAlertOnView:cv withMessage:err];
    }
}

-(void)acquireContractCard:(SPEContractCardView*)cv byPlayer:(NSUInteger)playerIndex
{
    [self dismissDeliveredContracts]; //Fix #015

    BOOL loadable = NO;
    NSInteger acqResult = [self.game acquireContract:cv.contract byPlayer:[self.game.players objectAtIndex:playerIndex]];
    if(acqResult == GE_IMMEDIATELY_LOADABLE)
    {
        loadable = YES;
        [self.candidatesToLoad addObject:cv.contract];
        [self displayBaloon];
    }
    else if(acqResult == GE_LOADABLE_LATER)
    {
        loadable = YES;
    }

    [self removeContractCardView:cv fromBoard:self.offersView];
    [self drawNewContractCard:cv.contract onBoard:[self getPlayerContractBoardForIndex:playerIndex] isLoadCandidate:loadable];
    cv = nil;

    if(self.game.playerOnTurn.isAI)
        [self AIExecuteShopping];
}

-(void)drawNewContractCard:(SPEContract *)newContract onBoard:(SPEContractBoardView *)targetBoard
{
    [self drawNewContractCard:newContract onBoard:targetBoard isLoadCandidate:NO];
}

-(void)drawNewContractCard:(SPEContract *)newContract onBoard:(SPEContractBoardView *)targetBoard isLoadCandidate:(BOOL)loadable
{
    //------------draw new contract card-------------
    int drawnCards = 0;
    NSArray* contractCards = isiPhone()? [targetBoard.contentScrollView subviews] : [targetBoard.contentView subviews];
    for (SPEContractCardView *cv in contractCards)
        if([cv isKindOfClass:[SPEContractCardView class]])
            if(!cv.contract.isDelivered && !cv.contract.isExpired)
                drawnCards++;

    [self refreshContractsScrollViewContentSize:(drawnCards+1) onBoard:targetBoard];

    CGRect rect = CGRectMake(
                             UI_CONTRACT_CARD_PADDING,
                             UI_CONTRACT_CARD_HEIGHT * drawnCards + UI_CONTRACT_CARD_PADDING * (drawnCards+1) + UI_BOARD_CONTENT_OFFSET,
                             UI_CONTRACT_CARD_WIDTH,
                             UI_CONTRACT_CARD_HEIGHT);

    SPEContractCardView *card = [[SPEContractCardView alloc] initWithFrame:rect
                                                              withContract:newContract
                                                                useAuction:self.game.useAuction
                                                                  expiring:self.game.contractExpiring 
                                                          withCurrencyCode:[self.game getCurrencyCode]];
    card.isLoadCandidate = loadable;

    //---set up contract card's gest. recognizers:---
    UITapGestureRecognizer *tap = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(tapContractCard:)];
    [card addGestureRecognizer:tap];
    UITapGestureRecognizer *tapL = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(tapLoadButton:)];
    [card.loadButton addGestureRecognizer:tapL];
    UITapGestureRecognizer *tapU = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(tapUnLoadButton:)];
    [card.unloadButton addGestureRecognizer:tapU];
    UITapGestureRecognizer *tapA = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(tapAuctionButton:)];
    [card.auctionButton addGestureRecognizer:tapA];

    //------------------------------------------------
    UIView *tgt = isiPhone()? targetBoard.contentScrollView : targetBoard.contentView;
    [tgt addSubview:card];
    UISwipeGestureRecognizer* swipeAway = [[UISwipeGestureRecognizer alloc] initWithTarget:self action:@selector(swapBoards)];
    swipeAway.direction = UISwipeGestureRecognizerDirectionRight;
    [card addGestureRecognizer:swipeAway];
    //------------------------------------------------
}

- (void)tapContractCard:(UITapGestureRecognizer *)rec
{
    if(!(!self.game.playerOnTurn.isAI || (self.inAuction && !self.game.playerOnAuctionTurn.isAI))) return; //disable clicking when AI plays

    AudioServicesPlaySystemSound(clickSound);

    SPEContractCardView *cv = (SPEContractCardView *)rec.view;
    if(cv.selected)
    {
        [self unselectAllContractCardsViews];
    }
    else
    {
        [self selectContractCardView:cv];
        if(isiPhone())
        {
            [self scrollToCardView:cv onBoard:(SPEContractBoardView*) [[[[cv superview]superview]superview]superview]]; //ugly, fix this

        }


    }

    if(cv)
       [cv setNeedsDisplay];

}


- (void)removeContractCardView:(SPEContractCardView *)cv fromBoard:(SPEContractBoardView*)board
{
    AudioServicesPlaySystemSound(swooshSound);

//    if(isiPhone())
//    {
//        CGFloat newY = board.contentScrollView.contentOffset.y - UI_CONTRACT_CARD_PADDING*2 - UI_CONTRACT_CARD_HEIGHT;
//        if(newY < 0) newY = 0;
//        [board.contentScrollView setContentOffset:CGPointMake(board.contentScrollView.contentOffset.x, newY)
//                                         animated:YES];
//    }

    CGFloat removedY = cv.frame.origin.y;
    //---animate remove
    cv.layer.shadowColor = [UIColor clearColor].CGColor;
    [UIView animateWithDuration:UI_REMOVE_CARD_DURATION
                     animations:^{
                         cv.transform = CGAffineTransformMakeRotation(M_PI_2);
                         cv.frame = CGRectMake(cv.frame.origin.x + UI_BOARD_SLIDE_AWAY_OFFSET, cv.frame.origin.y, cv.frame.size.width, cv.frame.size.height);
                     }
                     completion:^(BOOL finished){[cv removeFromSuperview];}
     ];
    //---
    [self.map removeRouteLayer];

    //shift remaining cards
    NSMutableArray *cardsToAnimate = [NSMutableArray new];

    NSArray* contractCards = isiPhone()? [board.contentScrollView subviews] : [board.contentView subviews];
    for(SPEContractCardView *cv in contractCards)
    {
        if([cv isKindOfClass:[SPEContractCardView class]])
        {
            if(cv.frame.origin.y > removedY) //move all subsequent cards
            {
                [cardsToAnimate addObject:cv];
            }
        }
    }
    if ([cardsToAnimate count] > 0) [self animateShiftContractCards:cardsToAnimate];


}

- (void)animateShiftContractCards:(NSMutableArray *)cards
{
    [UIView animateWithDuration:UI_CONTRACT_CARD_DURATION_MOVE delay:UI_CONTRACT_CARD_DURATION_DELAY options:(UIViewAnimationOptionCurveEaseInOut)
                     animations:^{
                        SPEContractCardView *currCard = (SPEContractCardView *)[cards objectAtIndex:0];
                         currCard.frame = CGRectMake(
                                                     currCard.frame.origin.x,
                                                     currCard.frame.origin.y - UI_CONTRACT_CARD_HEIGHT - UI_CONTRACT_CARD_PADDING,
                                                     currCard.frame.size.width,
                                                     currCard.frame.size.height);
                     }
                     completion:^(BOOL finished){
                         [cards removeObjectAtIndex:0];
                         if([cards count] > 0)
                             [self performSelector:@selector(animateShiftContractCards:) withObject:cards afterDelay:0.0];
                     }
     ];
}

- (void)selectContractCardView:(SPEContractCardView *)cv
{
    [self unselectAllContractCardsViews];

    //set various properties that handle hilight mode
    cv.selected = YES;
    [self scrollToNode:cv.contract.fromNode];
    [self.map drawRouteLayerForPath:[cv.contract.fromNode findRouteTo:cv.contract.toNode]];
}

- (void)unselectAllContractCardsViews
{

    for(SPEContractCardView *cv in [self getOffersCVs])
    {
        if([cv isKindOfClass:[SPEContractCardView class]])
        {
            //unselect code goes here (set properties thta handle hilight)
            //e.g.
            cv.selected = NO;
            [cv setNeedsDisplay];
        }
    }

    if(!self.inAuction)
    {
        for(SPEContractCardView *cv in [self getCurrentPlayerCVs])
        {
            if([cv isKindOfClass:[SPEContractCardView class]])
            {
                //unselect code goes here (set properties thta handle hilight)
                //e.g.
                cv.selected = NO;
                [cv setNeedsDisplay];
            }
        }
    }
    else
    {
        for(SPEContractCardView *cv in [self getCurrentAuctionPlayerCVs])
        {
            if([cv isKindOfClass:[SPEContractCardView class]])
            {
                //unselect code goes here (set properties thta handle hilight)
                //e.g.
                cv.selected = NO;
                [cv setNeedsDisplay];
            }
        }
    }

    [self.map removeRouteLayer];
}

@end
