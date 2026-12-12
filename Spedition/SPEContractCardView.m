//
//  SPEContractCardView.m
//  Spedition
//
//  Created by Hanzzo on 22.2.2014.
//  Copyright (c) 2014 Caputxa. All rights reserved.
//

#import "SPEContractCardView.h"
#import "SPEConstants.h"
#import "SPEOfferedContractsView.h"
#import "SPETools.h"

#define STAMP_ROTATION1  -M_PI/7
#define STAMP_ROTATION2  -M_PI/10

@implementation SPEContractCardView

TruckType _usedImageType;

- (id)initWithFrame:(CGRect)frame withContract:(SPEContract*)contract useAuction:(BOOL)auction expiring:(NSInteger)expiring withCurrencyCode:(CurrencyCode)currency
{
    self = [super initWithFrame:frame];
    if (self)
    {
        // Initialization code
        self.contract = contract;
        self.useAuction = auction;
        self.currencyCode = currency;
        self.useExpiring = expiring>0;
        self.expiring = expiring;
        
        self.backgroundColor = UI_COLOR_BG;
        //self.clipsToBounds = YES;
        self.layer.shadowOffset = CGSizeMake(-7, 10);
        self.layer.shadowRadius = 5;
        self.layer.shadowOpacity = 0.6;
        self.layer.shadowPath = [UIBezierPath bezierPathWithRect:self.bounds].CGPath;

        //--- new badge ---
        [self addSubview:self.newBadgeLabel];

        //round left to load
        [self addSubview:self.roundsLeftLabel];

        //--- design ---
        [self addSubview:self.companyLabel];
        [self addSubview:self.fromToLabel];
        [self addSubview:self.rewardLabel];
        //[self addSubview:self.unitsLabel1];
        [self addSubview:self.unitsLabel2];

        [self addSubview:self.truckView];

        //--- buttons and status labels ---
        [self addSubview:self.loadedLabel];
        [self addSubview:self.deliveredLabel];
        [self addSubview:self.expiredLabel];

        [self addSubview:self.loadButton];
        [self addSubview:self.unloadButton];
        [self addSubview:self.auctionButton];



    }
    return self;
}

- (id)initWithFrame:(CGRect)frame
{
    [NSException raise:@"wrong init" format:@"SPEContractCardView must initialize withContract"];
    return nil;
}

//-----------------------------------------------------------------------------------------------------------
typedef enum {company, destinations, reward, units1, units2, button, statusLoaded, statusDeliv, statusExpired, truckView, infoView} ControlType;

- (CGRect)getRectForControl:(ControlType)ctrlType
{
    switch(ctrlType)
    {
        case company:
            return CGRectMake(0, 5, self.bounds.size.width, 10);
        case destinations:
            return CGRectMake(0, 20, self.bounds.size.width, 20);
        case reward:
            return CGRectMake(0, 50, self.bounds.size.width, 15);
        case units1:
            //return CGRectMake(0, 65, self.bounds.size.width, 10);
            return CGRectMake(self.bounds.size.width/4, 70, self.bounds.size.width/2, 1);
        case units2:
            return CGRectMake(0, 75, self.bounds.size.width, 15);
        case button:
            if(UI_USER_INTERFACE_IDIOM() == UIUserInterfaceIdiomPad)
            {
                return CGRectMake(
                                  UI_CONTRACT_CARD_WIDTH - UI_CONTRACT_CARD_BUTTON_WIDTH - UI_CONTRACT_CARD_PADDING/2,
                                  UI_CONTRACT_CARD_HEIGHT - UI_CONTRACT_CARD_BUTTON_HEIGHT - UI_CONTRACT_CARD_PADDING/2,
                                  UI_CONTRACT_CARD_BUTTON_WIDTH,
                                  UI_CONTRACT_CARD_BUTTON_HEIGHT
                                  );
            }
            else
            {
                return  CGRectMake(
                                   UI_CONTRACT_CARD_WIDTH/2 - UI_CONTRACT_CARD_BUTTON_WIDTH/2,
                                   UI_CONTRACT_CARD_HEIGHT/2 - UI_CONTRACT_CARD_BUTTON_HEIGHT/2 + 5.0,
                                   UI_CONTRACT_CARD_BUTTON_WIDTH,
                                   UI_CONTRACT_CARD_BUTTON_HEIGHT
                                   );
            }
        case statusLoaded:
            if(UI_USER_INTERFACE_IDIOM() == UIUserInterfaceIdiomPad)
            {
                //return CGRectMake(UI_CONTRACT_CARD_WIDTH - 242, 57, 90, 30);
                return CGRectMake(UI_CONTRACT_CARD_WIDTH - 90, 57, 90, 30);
            }
            else
            {
                //return CGRectMake(UI_CONTRACT_CARD_WIDTH - 160, 47, 90, 30);
                return CGRectMake(UI_CONTRACT_CARD_WIDTH - 90, 47, 90, 30);
            }
        case statusDeliv:
            if(UI_USER_INTERFACE_IDIOM() == UIUserInterfaceIdiomPad)
            {
                //return CGRectMake(UI_CONTRACT_CARD_WIDTH - 240, 35, 80, 30);
                return CGRectMake(UI_CONTRACT_CARD_WIDTH - 90, 35, 90, 30);
            }
            else
            {
                //return CGRectMake(UI_CONTRACT_CARD_WIDTH - 160, 25, 80, 30);
                return CGRectMake(UI_CONTRACT_CARD_WIDTH - 90, 25, 90, 30);
            }
        case statusExpired:
            if(UI_USER_INTERFACE_IDIOM() == UIUserInterfaceIdiomPad)
            {
                return CGRectMake(UI_CONTRACT_CARD_WIDTH - 110, UI_CONTRACT_CARD_HEIGHT/2, 110, 30);
            }
            else
            {
                return CGRectMake(UI_CONTRACT_CARD_WIDTH - 110, UI_CONTRACT_CARD_HEIGHT/2, 110, 30);
            }
        case truckView:
//            return CGRectMake(
//                              35,
//                              UI_CONTRACT_CARD_HEIGHT/2 - UI_PLAYER_BOARD_CONTENT_HEIGHT/2 +8,
//                              UI_PLAYER_BOARD_TRUCK_WIDTH,
//                              UI_PLAYER_BOARD_CONTENT_HEIGHT);
            return CGRectMake(
                              UI_CONTRACT_TRUCK_LEFT,
                              UI_CONTRACT_CARD_HEIGHT/2 - UI_PLAYER_BOARD_CONTENT_HEIGHT/2 +8,
                              UI_CONTRACT_TRUCK_WIDTH,
                              UI_CONTRACT_TRUCK_HEIGHT);
        case infoView:
            return CGRectMake(-50, UI_CONTRACT_CARD_HEIGHT/2, 100, 30);

    }
}
//-----------------------------------------------------------------------------------------------------------
- (UIImageView *)truckView
{
    if(!_truckView) _truckView = [[UIImageView alloc] initWithFrame:[self getRectForControl:truckView]];
    //_truckView.backgroundColor = [UIColor cyanColor];
    _truckView.userInteractionEnabled = NO;

    if(self.contract.units <= 10)
    {
        _truckView.image = [UIImage imageNamed:[NSString stringWithFormat:@"van%lu", (unsigned long)self.contract.units]];
    }
    if(self.contract.units > 10 && self.contract.units <= 20)
    {
        _truckView.image = [UIImage imageNamed:[NSString stringWithFormat:@"truck%lu", (unsigned long)self.contract.units]];
    }
    if(self.contract.units > 20)
    {
        _truckView.image = [UIImage imageNamed:[NSString stringWithFormat:@"trailer%lu", (unsigned long)self.contract.units]];
    }

    return _truckView;
}

-(SPEBaloonView *)infoView
{
    if(!_infoView)
    {
        _infoView = [[SPEBaloonView alloc]initWithFrame:[self getRectForControl:infoView]];


    }
    return _infoView;
}

- (UILabel*)companyLabel
{
    if(!_companyLabel)
    {
        _companyLabel = [[UILabel alloc] initWithFrame:[self getRectForControl:company]];
        _companyLabel.textColor = UI_COLOR_FG;
        _companyLabel.backgroundColor = [UIColor clearColor];
        _companyLabel.text = self.contract.customer.name;
        _companyLabel.textAlignment =  NSTextAlignmentCenter;
        _companyLabel.font = UI_CONTRACT_FONT10;
    }
    return _companyLabel;
}

- (UILabel*)fromToLabel
{
    if(!_fromToLabel)
    {
        _fromToLabel = [[UILabel alloc] initWithFrame:[self getRectForControl:destinations]];
        _fromToLabel.textColor = UI_COLOR_FG;
        _fromToLabel.backgroundColor = [UIColor clearColor];
        _fromToLabel.text = [NSString stringWithFormat:@"%@ → %@", self.contract.fromNode.name, self.contract.toNode.name];
        _fromToLabel.textAlignment =  NSTextAlignmentCenter;
        _fromToLabel.font = (UI_USER_INTERFACE_IDIOM() == UIUserInterfaceIdiomPad) ? UI_CONTRACT_FONT20 : UI_CONTRACT_FONT15;

        NSDictionary *attrs = @{NSFontAttributeName: (UI_USER_INTERFACE_IDIOM() == UIUserInterfaceIdiomPad) ? UI_CONTRACT_FONT20 : UI_CONTRACT_FONT15};
        CGSize actSize = [_fromToLabel.text sizeWithAttributes:attrs];
        CGSize labelSize = [self getRectForControl:destinations].size;
        if(actSize.width > labelSize.width)
        {
            _fromToLabel.font = (UI_USER_INTERFACE_IDIOM() == UIUserInterfaceIdiomPad) ? UI_CONTRACT_FONT15 : UI_CONTRACT_FONT13;
        }

    }
    return _fromToLabel;
}

- (UILabel*)rewardLabel
{
    if(!_rewardLabel)
    {
        _rewardLabel = [[UILabel alloc] initWithFrame:[self getRectForControl:reward]];
        _rewardLabel.textColor = UI_COLOR_FG;
        _rewardLabel.backgroundColor = [UIColor clearColor];
        _rewardLabel.text = [SPETools getMoneyStringFromInt:self.contract.actualReward withCurrency:self.currencyCode];
        _rewardLabel.textAlignment =  NSTextAlignmentCenter;
        _rewardLabel.font = UI_CONTRACT_FONT15;
    }
    return _rewardLabel;
}

- (UILabel*)unitsLabel1
{
    if(!_unitsLabel1)
    {
        _unitsLabel1 = [[UILabel alloc] initWithFrame:[self getRectForControl:units1]];
//        _unitsLabel1.textColor = UI_COLOR_FG;
//        _unitsLabel1.backgroundColor = [UIColor clearColor];
//        _unitsLabel1.text = [NSString stringWithFormat:@"%@", [SPETools getCargoStringForCount: self.contract.units includeWhite:YES]];
//        _unitsLabel1.textAlignment =  NSTextAlignmentCenter;
//        _unitsLabel1.font = UI_CONTRACT_FONT10;

        _unitsLabel1.layer.borderColor = [UIColor lightGrayColor].CGColor;
        _unitsLabel1.layer.borderWidth =1.0;

    }
    return _unitsLabel1;


}

- (UILabel*)unitsLabel2
{
    if(!_unitsLabel2)
    {
        _unitsLabel2 = [[UILabel alloc] initWithFrame:[self getRectForControl:units2]];
        _unitsLabel2.textColor = UI_COLOR_FG;
        _unitsLabel2.backgroundColor = [UIColor clearColor];

        NSString *palletsStr;
        if(self.contract.units == 1) palletsStr = R_PALLETS_1;
        else if(self.contract.units > 1 && self.contract.units < 5) palletsStr = R_PALLETS_234;
        else palletsStr = R_PALLETS_5_OR_MORE;

        _unitsLabel2.text = [NSString stringWithFormat:@"%lu %@", (unsigned long)self.contract.units, palletsStr];
        _unitsLabel2.textAlignment =  NSTextAlignmentCenter;
        _unitsLabel2.font = UI_CONTRACT_FONT15;
    }
    return _unitsLabel2;
}

-(UILabel *)newBadgeLabel
{
    if(!_newBadgeLabel)
    {
        _newBadgeLabel = [[UILabel alloc] initWithFrame:CGRectMake(5, UI_CONTRACT_CARD_HEIGHT - 30, 80, 30)];
        _newBadgeLabel.font = UI_CONTRACT_FONT10;
        _newBadgeLabel.textColor = [UIColor orangeColor];
        _newBadgeLabel.text = [NSString stringWithFormat:@"⭐️ %@", R_NEW];
        _newBadgeLabel.textAlignment = NSTextAlignmentLeft;
        //_newBadgeLabel.backgroundColor = [UIColor blueColor];
    }
    return _newBadgeLabel;
}

-(SPERoundsLeftView *)roundsLeftLabel
{
    if(!_roundsLeftLabel)
    {
        _roundsLeftLabel = [[SPERoundsLeftView alloc] initWithFrame:CGRectMake(UI_CONTRACT_CARD_WIDTH - 30.0, UI_CONTRACT_CARD_HEIGHT - 30.0, 30.0, 30.0)];
        //_roundsLeftLabel.font = UI_CONTRACT_FONT10;
        //_roundsLeftLabel.textColor = [UIColor greenColor];
        //_roundsLeftLabel.text = [NSString stringWithFormat:@"⭐️ %@", R_NEW];
        //_roundsLeftLabel.textAlignment = NSTextAlignmentLeft;

        _roundsLeftLabel.hidden = YES;

    }
    return _roundsLeftLabel;
}

//----buttons----
- (UIButton*)loadButton
{
    if(!_loadButton)
    {
        _loadButton = [[UIButton alloc] initWithFrame:[self getRectForControl:button]];
        [_loadButton setTitle:R_LOAD forState:UIControlStateNormal];
        [_loadButton setTitleColor:[UIColor blackColor] forState:UIControlStateNormal];
        [_loadButton setTitleColor:[UIColor whiteColor] forState:UIControlStateHighlighted];
        [_loadButton setClipsToBounds:YES];
        [_loadButton.titleLabel setFont:UI_CONTRACT_FONT15];
        [_loadButton setBackgroundColor: UI_COLOR_LIGHTBLUE];
        [_loadButton setBackgroundImage:UI_BUTTON_PRESSED_COLOR_INV forState:UIControlStateHighlighted];
        [_loadButton.layer setBorderColor:UI_COLOR_FG.CGColor];
        [_loadButton.layer setBorderWidth:UI_BOARD_BORDER_WIDTH];
        [_loadButton.layer setCornerRadius:8.0];

        [_loadButton setHidden:YES];
    }
    return _loadButton;
}

- (UIButton*)unloadButton
{
    if(!_unloadButton)
    {
        _unloadButton = [[UIButton alloc] initWithFrame:[self getRectForControl:button]];
        [_unloadButton setTitle:R_UNLOAD forState:UIControlStateNormal];
        [_unloadButton setTitleColor:[UIColor blackColor] forState:UIControlStateNormal];
        [_unloadButton setTitleColor:[UIColor whiteColor] forState:UIControlStateHighlighted];
        [_unloadButton setClipsToBounds:YES];
        [_unloadButton.titleLabel setFont:UI_CONTRACT_FONT15];
        [_unloadButton setBackgroundColor: [UIColor yellowColor]];
        [_unloadButton setBackgroundImage:UI_BUTTON_PRESSED_COLOR_INV forState:UIControlStateHighlighted];
        [_unloadButton.layer setBorderColor:UI_COLOR_FG.CGColor];
        [_unloadButton.layer setBorderWidth:UI_BOARD_BORDER_WIDTH];
        [_unloadButton.layer setCornerRadius:8.0];

        [_unloadButton setHidden:YES];

    }
    return _unloadButton;
}

- (UIButton*)auctionButton
{
    if(!_auctionButton)
    {
        _auctionButton = [[UIButton alloc] initWithFrame:[self getRectForControl:button]];

        if(self.useAuction)
            [_auctionButton setTitle:R_AUCTION forState:UIControlStateNormal];
        else
            [_auctionButton setTitle:R_ACQUIRE forState:UIControlStateNormal];

        [_auctionButton setTitleColor:[UIColor blackColor] forState:UIControlStateNormal];
        [_auctionButton setTitleColor:[UIColor whiteColor] forState:UIControlStateHighlighted];
        [_auctionButton setClipsToBounds:YES];
        [_auctionButton.titleLabel setFont:UI_CONTRACT_FONT15];
        [_auctionButton setBackgroundColor: [UIColor whiteColor]];
        [_auctionButton setBackgroundImage:UI_BUTTON_PRESSED_COLOR_INV forState:UIControlStateHighlighted];
        [_auctionButton setClipsToBounds:YES];
        [_auctionButton.layer setBorderColor:UI_COLOR_FG.CGColor];
        [_auctionButton.layer setBorderWidth:UI_BOARD_BORDER_WIDTH];
        [_auctionButton.layer setCornerRadius:8.0];

        [_auctionButton setHidden:YES];

    }
    return _auctionButton;
}


//-----labels-----
- (UILabel *)loadedLabel
{
    if(!_loadedLabel)
    {
        _loadedLabel = [[UILabel alloc] initWithFrame:[self getRectForControl:statusLoaded]];
        [_loadedLabel setFont:UI_CONTRACT_FONT15BOLD];
        [_loadedLabel setText:R_LOADED];
        [_loadedLabel setTextColor:UI_COLOR_DARKBLUE];
        [_loadedLabel setTextAlignment:NSTextAlignmentCenter];
        [_loadedLabel.layer setBorderWidth:4.0];
        [_loadedLabel.layer setBorderColor:UI_COLOR_DARKBLUE.CGColor];
        [_loadedLabel setTransform:CGAffineTransformConcat(CGAffineTransformMakeRotation(STAMP_ROTATION1), CGAffineTransformMakeScale(5,5))];
        [_loadedLabel setAlpha:0.0];
    }
    return _loadedLabel;
}

- (UILabel *)deliveredLabel
{
    if(!_deliveredLabel)
    {
        _deliveredLabel = [[UILabel alloc] initWithFrame:[self getRectForControl:statusDeliv]];
        [_deliveredLabel setFont:UI_CONTRACT_FONT15BOLD];
        [_deliveredLabel setText:R_DELIVERED];
        [_deliveredLabel setTextColor:UI_COLOR_DARKRED];
        [_deliveredLabel setTextAlignment:NSTextAlignmentCenter];
        [_deliveredLabel.layer setBorderWidth:4.0];
        [_deliveredLabel.layer setBorderColor:UI_COLOR_DARKRED.CGColor];
        [_deliveredLabel setAlpha:0.0];
        [_deliveredLabel setTransform:CGAffineTransformConcat(CGAffineTransformMakeRotation(STAMP_ROTATION2), CGAffineTransformMakeScale(5,5))];
    }
    return _deliveredLabel;
}

- (UILabel *)expiredLabel
{
    if(!_expiredLabel)
    {
        _expiredLabel = [[UILabel alloc] initWithFrame:[self getRectForControl:statusExpired]];
        [_expiredLabel setFont:UI_CONTRACT_FONT15BOLD];
        [_expiredLabel setText:R_EXPIRED];
        [_expiredLabel setTextColor:UI_COLOR_DARKRED];
        [_expiredLabel setTextAlignment:NSTextAlignmentCenter];
        [_expiredLabel.layer setBorderWidth:4.0];
        [_expiredLabel.layer setBorderColor:UI_COLOR_DARKRED.CGColor];
        [_expiredLabel setAlpha:0.0];
        [_expiredLabel setTransform:CGAffineTransformConcat(CGAffineTransformMakeRotation(STAMP_ROTATION2), CGAffineTransformMakeScale(5,5))];
    }
    return _expiredLabel;
}


//-----------------------------------------------------------------------------------------------------------
 //Only override drawRect: if you perform custom drawing.
 //An empty implementation adversely affects performance during animation.
- (void)drawRect:(CGRect)rect
{
    //NSLog(@"from-to:%@\nself.isLoadCandidate=%d\nself.isUnLoadCandidate=%d\nself.contract.isLoaded=%d\nself.contract.isDelivered=%d\nself.selected=%d\nself.contract.isSold=%d",[NSString stringWithFormat:@"%@-%@", self.contract.fromNode.name, self.contract.toNode.name],self.isLoadCandidate, self.isUnLoadCandidate,self.contract.isLoaded,self.contract.isDelivered,self.selected,self.contract.isSold);

    if(self.isLoadCandidate)
    {
        [self.loadButton setHidden:NO];
    }
    else if(self.isUnLoadCandidate)
    {
        [self fadeInLabel:self.loadedLabel withRotation:STAMP_ROTATION1];
        [self.unloadButton setHidden:NO];
    }
    else if(self.contract.isLoaded)
    {
        [self fadeInLabel:self.loadedLabel withRotation:STAMP_ROTATION1];
        [self.loadButton setHidden:YES];
        if(self.selected) [self highlight];
    }
    else if(self.contract.isDelivered)
    {
        [self fadeInLabel:self.deliveredLabel withRotation:STAMP_ROTATION2]; //fadeOutLabel:self.loadedLabel];
        [self.unloadButton setHidden:YES];
        [self.loadButton setHidden:YES];
        if(self.selected) [self highlight];
    }
    else if(self.contract.isExpired)
    {
        [self fadeInLabel:self.expiredLabel withRotation:STAMP_ROTATION2]; //fadeOutLabel:self.loadedLabel];
        [self.unloadButton setHidden:YES];
        [self.loadButton setHidden:YES];
        if(self.selected) [self highlight];
    }
    else if(self.selected && !self.contract.isSold)
    {
        if(!self.inAuction)
        {
            NSString * language = [[NSLocale preferredLanguages] objectAtIndex:0];
            if([language isEqualToString:@"ja"])
            {
                [self.auctionButton.titleLabel setFont:UI_CONTRACT_FONT10];
            }
            [self.auctionButton setHidden:NO];
        }
        else
        {
            [self.auctionButton setHidden:YES];
        }
        [self highlight];
    }
    else if(self.selected)
    {
        [self highlight];
    }
    else
    {
        //default appearance;
        self.layer.borderColor = UI_COLOR_FG.CGColor;
        self.layer.borderWidth = 1.0;

        [self.loadButton setHidden:YES];
        [self.unloadButton setHidden:YES];
        [self.auctionButton setHidden:YES];
    }

    if(self.contract.age > 3)
    {
        self.newBadgeLabel.hidden = YES;
    }

    //v1.1
    if(self.useExpiring && self.contract.isSold && !self.contract.isLoaded && !self.isLoadCandidate && !self.contract.isDelivered)
    {
        self.roundsLeftLabel.hidden = NO;
        self.roundsLeftLabel.percent = (self.contract.roundsLeft / (float)self.expiring)*100.0;
        self.roundsLeftLabel.valueLabel.text = [NSString stringWithFormat:@"%ld", (long)self.contract.roundsLeft];
        [self.roundsLeftLabel setNeedsDisplay];
    }
    else
    {
        self.roundsLeftLabel.hidden = YES;
    }
}

- (void)highlight
{
    //white border
    self.layer.borderColor = UI_COLOR_FG.CGColor;
    self.layer.borderWidth = 3.0;

}

-(void)showInfoView
{
    [self addSubview:self.infoView];
}
-(void)hideInfoView
{
    [self.infoView removeFromSuperview];
}

- (void)fadeInLabel:(UILabel*)labelToFadeIn withRotation:(float)rotation
{
    if(labelToFadeIn.alpha == 0.0)
    {
        [UIView animateWithDuration:UI_STAMP_LABEL_FADE_DURATION
                         animations:^{
                             labelToFadeIn.alpha = 1.0;
                             labelToFadeIn.transform =CGAffineTransformConcat(CGAffineTransformMakeRotation(rotation), CGAffineTransformMakeScale(1,1));
                         }
                         completion:nil];
    }
}


- (void)fadeInLabel:(UILabel*)labelToFadeIn fadeOutLabel:(UILabel*)labelToFadeOut
{
    if(labelToFadeIn.alpha == 0.0)
    {
        [UIView animateWithDuration:UI_STAMP_LABEL_FADE_DURATION/2
                         animations:^{
                             [labelToFadeOut setAlpha:0.0];
                         }
                         completion:^(BOOL finished){
                             [UIView animateWithDuration:UI_STAMP_LABEL_FADE_DURATION animations:^{[labelToFadeIn setAlpha:1.0]; labelToFadeIn.transform =CGAffineTransformConcat(CGAffineTransformMakeRotation(STAMP_ROTATION2), CGAffineTransformMakeScale(1,1));}];
                         }];
    }
}


@end
