//
//  SPEAuctionView.m
//  Spedition
//
//  Created by Hanzzo on 19.4.2014.
//  Copyright (c) 2014 Caputxa. All rights reserved.
//

#import "SPEAuctionView.h"
#define NEXT_BID_LOWERED_BY_PERCENTAGE     10

@implementation SPEAuctionView


// init controls
-(CGRect) getRectForPVWithIdx:(NSUInteger)idx
{
    return CGRectMake(
                      UI_AUCTION_PV_PAD,
                      UI_AUCTION_BOARD_CONTENT_OFFSET + UI_AUCTION_BOARD_HEIGHT*idx + UI_AUCTION_PV_PAD + (UI_AUCTION_PV_PAD/2)*idx,
                      UI_AUCTION_BOARD_WIDTH - 2*UI_AUCTION_PV_PAD ,
                      UI_AUCTION_BOARD_HEIGHT);

}

-(UIView *)player1View
{
    if(!_player1View) _player1View = [[UIView alloc] initWithFrame: [self getRectForPVWithIdx:0]];

    return _player1View;
}
-(UIView *)player2View
{
    if(!_player2View) _player2View = [[UIView alloc] initWithFrame: [self getRectForPVWithIdx:1]];
    return _player2View;
}
-(UIView *)player3View
{
    if(!_player3View) _player3View = [[UIView alloc] initWithFrame: [self getRectForPVWithIdx:2]];
    return _player3View;
}
-(UIView *)player4View
{
    if(!_player4View) _player4View = [[UIView alloc] initWithFrame: [self getRectForPVWithIdx:3]];
    return _player4View;
}

-(CGRect)getRectForPlayerLabel
{
    if(UI_USER_INTERFACE_IDIOM() == UIUserInterfaceIdiomPad)
    {
        //return CGRectMake(5, 3, 80, 25);
        return CGRectMake(5, 3, 80, 40);
    }
    else
    {
        return CGRectMake(5, 3, 80, 25);
    }
}
-(CGRect)getRectForButton1
{
    if(UI_USER_INTERFACE_IDIOM() == UIUserInterfaceIdiomPad)
    {
        //return CGRectMake(88, 3, 223, 25);
        return CGRectMake(88, 3, 185, 40);
    }
    else
    {
        return CGRectMake(88, 3, 180, 25);
    }
}
-(CGRect)getRectForButton2
{
    if(UI_USER_INTERFACE_IDIOM() == UIUserInterfaceIdiomPad)
    {
        //return CGRectMake(314, 3, 60, 25);
        return CGRectMake(276, 3, 100, 40);
    }
    else
    {
        return CGRectMake(274, 3, 60, 25);
    }

}
//-------------------------
-(UILabel *)player1Label
{
    if(!_player1Label) _player1Label = [[UILabel alloc] initWithFrame:[self getRectForPlayerLabel]];
    return _player1Label;
}
-(UIButton *)player1BidButton
{
    if(!_player1BidButton) _player1BidButton = [[UIButton alloc] initWithFrame:[self getRectForButton1]];
    return _player1BidButton;
}
-(UIButton *)player1PassButton
{
    if(!_player1PassButton) _player1PassButton = [[UIButton alloc ] initWithFrame:[self getRectForButton2]];
    return _player1PassButton;
}
//----------------------------
//-------------------------
-(UILabel *)player2Label
{
    if(!_player2Label) _player2Label = [[UILabel alloc] initWithFrame:[self getRectForPlayerLabel]];
    return _player2Label;
}
-(UIButton *)player2BidButton
{
    if(!_player2BidButton) _player2BidButton = [[UIButton alloc] initWithFrame:[self getRectForButton1]];
    return _player2BidButton;
}
-(UIButton *)player2PassButton
{
    if(!_player2PassButton) _player2PassButton = [[UIButton alloc ] initWithFrame:[self getRectForButton2]];
    return _player2PassButton;
}
//----------------------------
//-------------------------
-(UILabel *)player3Label
{
    if(!_player3Label) _player3Label = [[UILabel alloc] initWithFrame:[self getRectForPlayerLabel]];
    return _player3Label;
}
-(UIButton *)player3BidButton
{
    if(!_player3BidButton) _player3BidButton = [[UIButton alloc] initWithFrame:[self getRectForButton1]];
    return _player3BidButton;
}
-(UIButton *)player3PassButton
{
    if(!_player3PassButton) _player3PassButton = [[UIButton alloc ] initWithFrame:[self getRectForButton2]];
    return _player3PassButton;
}
//----------------------------
//-------------------------
-(UILabel *)player4Label
{
    if(!_player4Label) _player4Label = [[UILabel alloc] initWithFrame:[self getRectForPlayerLabel]];
    return _player4Label;
}
-(UIButton *)player4BidButton
{
    if(!_player4BidButton) _player4BidButton = [[UIButton alloc] initWithFrame:[self getRectForButton1]];
    return _player4BidButton;
}
-(UIButton *)player4PassButton
{
    if(!_player4PassButton) _player4PassButton = [[UIButton alloc ] initWithFrame:[self getRectForButton2]];
    return _player4PassButton;
}
//----------------------------


- (id)initWithFrame:(CGRect)frame withGame:(SPEGameEngine*)game
{
    self = [super initWithFrame:frame];
    if (self)
    {
        self.backgroundColor = [[UIColor whiteColor] colorWithAlphaComponent:UI_BOARD_BG_ALPHA];
       
        self.border = [[UIView alloc] initWithFrame:CGRectMake(0.0,0.0, frame.size.width, frame.size.height)];
        self.border.backgroundColor = [UIColor clearColor];
        self.border.layer.borderWidth = UI_BOARD_BORDER_WIDTH;
        self.border.layer.borderColor = UI_COLOR_FG.CGColor;
        self.border.userInteractionEnabled = YES;
        self.border.clipsToBounds = YES;
        [self addSubview:self.border];

        self.captionLabel = [[UILabel alloc] initWithFrame:CGRectMake(0,
                                                                  -(UI_BOARD_LABEL_HEIGHT/2),
                                                                  UI_BOARD_LABEL_WIDTH,
                                                                  UI_BOARD_LABEL_HEIGHT)];
        self.captionLabel.center = CGPointMake(self.border.center.x, _captionLabel.center.y);
        self.captionLabel.textColor = UI_COLOR_FG;
        self.captionLabel.backgroundColor = UI_COLOR_BG;
        self.captionLabel.layer.borderColor = UI_COLOR_FG.CGColor;
        self.captionLabel.layer.borderWidth = UI_BOARD_BORDER_WIDTH;
        self.captionLabel.textAlignment = NSTextAlignmentCenter;
        self.captionLabel.font = UI_BORAD_LABEL_FONT;
        self.captionLabel.text = R_AUCTION;
        [self addSubview:self.captionLabel];


        self.game = game;
        //add player views to root

        [self insertSubview:self.player1View belowSubview:self.captionLabel];
        [self insertSubview:self.player2View belowSubview:self.captionLabel];
        [self insertSubview:self.player3View belowSubview:self.captionLabel];
        [self insertSubview:self.player4View belowSubview:self.captionLabel];

        [self addButtons];

        _playerViews = @[self.player1View, self.player2View, self.player3View, self.player4View];
        _playerBidButtons = @[self.player1BidButton, self.player2BidButton, self.player3BidButton, self.player4BidButton];
        _playerPassButtons = @[self.player1PassButton, self.player2PassButton, self.player3PassButton, self.player4PassButton];
        _playerLabels = @[self.player1Label, self.player2Label, self.player3Label, self.player4Label];


        
//        if([self.playersInAuction count] == 1)
//        {
//            [self auctionWillEnd];
//        }
//        
//        if(self.game.playerOnAuctionTurn.isAI)
//        {
//            [self AIDecide];
//        }

        

    }
    return self;
}

-(void)addButtons
{
    //add label+buttons
    for(UIView *pv in self.playerViews)
    {
        for(UIView *sv in [pv subviews])
        {
            [sv removeFromSuperview];
        }
    }

    [self.player1View addSubview:self.player1Label];
    //if(![self.player1BidButton superview])
        [self.player1View addSubview:self.player1BidButton];
    //if(![self.player1PassButton superview])
        [self.player1View addSubview:self.player1PassButton];

    [self.player2View addSubview:self.player2Label];
    //if(![self.player2BidButton superview])
        [self.player2View addSubview:self.player2BidButton];
    //if(![self.player2PassButton superview])
        [self.player2View addSubview:self.player2PassButton];

    [self.player3View addSubview:self.player3Label];
    //if(![self.player3BidButton superview])
        [self.player3View addSubview:self.player3BidButton];
    //if(![self.player3PassButton superview])
        [self.player3View addSubview:self.player3PassButton];

    [self.player4View addSubview:self.player4Label];
    //if(![self.player4BidButton superview])
        [self.player4View addSubview:self.player4BidButton];
    //if(![self.player4PassButton superview])
        [self.player4View addSubview:self.player4PassButton];
}

-(void)startAuctionOnContract:(SPEContractCardView*)cv
{
    self.hidden = NO;
    self.firstBid = YES;

    _cv = cv;
    [self addButtons];

//    self.player1View.hidden = NO; //[self.game.players count]<1;
//    self.player2View.hidden = [self.game.players count]<2;
//    self.player3View.hidden = [self.game.players count]<3;
//    self.player4View.hidden = [self.game.players count]<4;

    for (int p=0; p<[self.game.players count]; p++)
    {
        UIView* playerView =  [_playerViews objectAtIndex:p];
        UILabel* playerLabel = [_playerLabels objectAtIndex:p];
        UIButton* bidButton = [_playerBidButtons objectAtIndex:p];
        UIButton* passButton = [_playerPassButtons objectAtIndex:p];
        SPEPlayer* thisPlayer = (SPEPlayer*)[self.game.players objectAtIndex:p];
        NSInteger nextBid = [self getNextBidValue];

        playerView.alpha = 1.0;
        playerView.backgroundColor = [thisPlayer.color colorWithAlphaComponent:UI_AUCTION_PLAYER_VIEW_ALPHA];
        playerLabel.text = thisPlayer.name;
        playerLabel.font = UI_AUCTION_BUTTON_FONT;
        [playerView.layer setBorderColor:[UIColor blackColor].CGColor];
        [playerView.layer setBorderWidth:1.0];
        [playerView.layer setCornerRadius:3.0];


        //---bid button--
        [bidButton.titleLabel setFont:UI_AUCTION_BUTTON_FONT];

        [bidButton setTitle:R_WAITING
                   forState:UIControlStateDisabled];

        [bidButton setTitle:[NSString stringWithFormat:R_BID, [SPETools getMoneyStringFromInt:nextBid
                                                                                    isAuction:YES
                                                                                 withCurrency:[self.game getCurrencyCode]]]
                   forState:UIControlStateNormal];

        [bidButton setTitleColor:[UIColor blackColor]
                        forState:UIControlStateDisabled];

        [bidButton setTitleColor:[UIColor blackColor]
                        forState:UIControlStateNormal];

        //inverted when pressed
        [bidButton setTitleColor:[UIColor whiteColor]
                        forState:UIControlStateHighlighted];

        [bidButton setBackgroundImage:[UIImage imageNamed:@"black"]
                             forState:UIControlStateHighlighted];

        [bidButton setClipsToBounds:YES];


        //[bidButton setBackgroundColor:thisPlayer.color];
        [bidButton setBackgroundColor:[UIColor clearColor]];
        [bidButton.layer setBorderColor:[UIColor blackColor].CGColor];
        [bidButton.layer setCornerRadius:UI_AUCTION_BUTTON_RADIUS];

        [bidButton.titleLabel setAdjustsFontSizeToFitWidth:YES];

        //---pass button---
        [passButton.titleLabel setFont:UI_AUCTION_BUTTON_FONT];
        [passButton setTitle:@""
                    forState:UIControlStateDisabled];

        [passButton setTitle:R_NOT_INTERESTED
                    forState:UIControlStateNormal];

        [passButton setTitleColor:[UIColor blackColor]
                         forState:UIControlStateDisabled];

        [passButton setTitleColor:[UIColor blackColor]
                         forState:UIControlStateNormal];

        //inverted when pressed
        [passButton setTitleColor:[UIColor whiteColor]
                        forState:UIControlStateHighlighted];

        [passButton setBackgroundImage:[UIImage imageNamed:@"black"]
                             forState:UIControlStateHighlighted];

        [passButton setClipsToBounds:YES];

        //[passButton setBackgroundColor:thisPlayer.color];
        [passButton setBackgroundColor:[UIColor clearColor]];
        [passButton.layer setBorderColor:[UIColor blackColor].CGColor];
        [passButton.layer setCornerRadius:UI_AUCTION_BUTTON_RADIUS];

        [passButton.titleLabel setAdjustsFontSizeToFitWidth:YES];

    }

    self.game.playerOnAuctionTurn = self.game.playerOnTurn;
    self.playersInAuction = [self.game.players mutableCopy];


    [self updateTextsAndColors];

    //------ 5-contracts players cannot participate:------------------
    for(SPEPlayer *p in self.playersInAuction)
    {
        if ([p.contracts count]==5 || p.capacity < _cv.contract.units)
        {
            //[self.playersInAuction removeObject:p];
            NSUInteger idx = [self.game.players indexOfObject:p];
            UIView* fullplayerView = [_playerViews objectAtIndex:idx];
            UIButton* fullPlayerBidBtn = [_playerBidButtons objectAtIndex:idx];
            [fullplayerView setAlpha:0.5];
            [fullPlayerBidBtn setTitle:R_CANT_PARTICIPATE forState:UIControlStateDisabled];
        }
    }
    // Find the players to remove
    NSMutableArray *toDelete = [NSMutableArray array];
    for(SPEPlayer *p in self.playersInAuction)
        if ([p.contracts count]==5 || p.capacity < _cv.contract.units)
            [toDelete addObject:p];

    // Remove them
    [self.playersInAuction removeObjectsInArray:toDelete];
    //-----------------------------------------------------------------


}

#pragma mark ______________________________ utility ______________________________
-(void)nextPlayer
{
    NSUInteger nextPlayerIdx;
    NSUInteger n = 1;
    SPEPlayer *nextPlayer = nil;

    do
    {
        nextPlayerIdx = [self.game.players indexOfObject:self.game.playerOnAuctionTurn] + n++;
        if(nextPlayerIdx >= [self.game.players count])
        {
            nextPlayerIdx -= [self.game.players count];
        }
        nextPlayer = (SPEPlayer*)[self.game.players objectAtIndex:nextPlayerIdx];

    } while (![self.playersInAuction containsObject:nextPlayer]);


    self.game.playerOnAuctionTurn = nextPlayer;
    [self updateTextsAndColors];

}

- (void)updateTextsAndColors
{

    NSInteger nextBid;
    if(self.firstBid)
        nextBid = _cv.contract.actualReward;
    else
        nextBid = [self getNextBidValue]; //%


    for(NSUInteger p=0; p<[self.game.players count]; p++)
    {
        UIView* playerView = [_playerViews objectAtIndex:p];
        UIButton* bidButton = [_playerBidButtons objectAtIndex:p];
        UIButton* passButton = [_playerPassButtons objectAtIndex:p];

        [bidButton setTitle:[NSString stringWithFormat:R_BID, [SPETools getMoneyStringFromInt:nextBid isAuction:YES withCurrency:[self.game getCurrencyCode]]]
                   forState:UIControlStateNormal];

        if(p == [self.game.players indexOfObject:self.game.playerOnAuctionTurn]) //bidding player
        {
            if(self.game.playerOnAuctionTurn.isAI)
            {
                [bidButton setTitle:R_THINKING forState:UIControlStateDisabled];
                [bidButton setEnabled:NO];
                [bidButton.layer setBorderWidth:0];
                [passButton setEnabled:NO];
                [passButton.layer setBorderWidth:0];
            }
            else
            {
                [bidButton setEnabled:YES];
                [bidButton.layer setBorderWidth:1];
                [passButton setEnabled:YES];
                [passButton.layer setBorderWidth:1];
            }
            playerView.backgroundColor = [self.game.playerOnAuctionTurn.color colorWithAlphaComponent:UI_AUCTION_PLAYER_VIEW_ALPHA];


        }
        else
        {
            [bidButton setEnabled:NO];
            [bidButton.layer setBorderWidth:0];
            [passButton setEnabled:NO];
            [passButton.layer setBorderWidth:0];

            playerView.backgroundColor = [[UIColor whiteColor] colorWithAlphaComponent:UI_AUCTION_PLAYER_VIEW_ALPHA];

        }
    }


}

-(NSInteger)getNextBidValue
{
    NSInteger value = _cv.contract.actualReward - (_cv.contract.maxReward/100 * NEXT_BID_LOWERED_BY_PERCENTAGE); //lowered by n%
    return value<0? 0:value;
}



@end
