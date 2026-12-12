//
//  SPEAuctionView.h
//  Spedition
//
//  Created by Hanzzo on 19.4.2014.
//  Copyright (c) 2014 Caputxa. All rights reserved.
//

#import "SPEContractBoardView.h"
#import "SPEContractCardView.h"



@interface SPEAuctionView :  SPEBoardView

@property (nonatomic) UIView *border;
@property (nonatomic) UILabel *captionLabel;

@property (nonatomic) NSArray* playerViews;
@property (nonatomic) NSArray* playerBidButtons;
@property (nonatomic) NSArray* playerPassButtons;
@property (nonatomic) NSArray* playerLabels;

@property (nonatomic) SPEContractCardView* cv;

@property (nonatomic) UIView *player1View;
@property (nonatomic) UIView *player2View;
@property (nonatomic) UIView *player3View;
@property (nonatomic) UIView *player4View;
@property (nonatomic) UIButton *player1BidButton;
@property (nonatomic) UIButton *player2BidButton;
@property (nonatomic) UIButton *player3BidButton;
@property (nonatomic) UIButton *player4BidButton;
@property (nonatomic) UIButton *player1PassButton;
@property (nonatomic) UIButton *player2PassButton;
@property (nonatomic) UIButton *player3PassButton;
@property (nonatomic) UIButton *player4PassButton;
@property (nonatomic) UILabel *player1Label;
@property (nonatomic) UILabel *player2Label;
@property (nonatomic) UILabel *player3Label;
@property (nonatomic) UILabel *player4Label;

@property (nonatomic) NSMutableArray* playersInAuction;
@property (nonatomic) BOOL firstBid;

@property (nonatomic) SPEGameEngine* game;

- (id)initWithFrame:(CGRect)frame withGame:(SPEGameEngine*)game;
-(void)startAuctionOnContract:(SPEContractCardView*)cv;
-(NSInteger)getNextBidValue;
-(void)nextPlayer;



//localization
#define R_NOT_INTERESTED NSLocalizedStringFromTable(@"R_NOT_INTERESTED", @"SPEAuctionView", @"Not interested")
#define R_PLACED_BID NSLocalizedStringFromTable(@"R_PLACED_BID", @"SPEAuctionView", @"Placed bid: %@")
#define R_WAITING NSLocalizedStringFromTable(@"R_WAITING", @"SPEAuctionView", @"Waiting...")
#define R_BID NSLocalizedStringFromTable(@"R_BID", @"SPEAuctionView", @"I'll do it for %@")
#define R_CANT_PARTICIPATE NSLocalizedStringFromTable(@"R_CANT_PARTICIPATE", @"SPEAuctionView", @"Can't participate")
#define R_WAITING_FOR NSLocalizedStringFromTable(@"R_WAITING_FOR", @"SPEAuctionView", @"Waiting for %@ to place bid...")
#define R_AUCTION_WINNER NSLocalizedStringFromTable(@"R_AUCTION_WINNER", @"SPEAuctionView", @"Auction winner!")
#define R_THINKING NSLocalizedStringFromTable(@"R_THINKING", @"SPEAuctionView", @"Thinking...")



@end
