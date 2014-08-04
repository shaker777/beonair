//
//  StoreView_iPad.h
//  Speakermate
//
//  Created by Alexander Troitsky on 23.04.13.
//  Copyright (c) 2013 shaker@me.com. All rights reserved.
//

#import <UIKit/UIKit.h>
#import "CellStore.h"
#import "LocalizationSystem.h"
#import "BeonairIAPHelper.h"
#import <StoreKit/StoreKit.h>
#import "MBProgressHUD.h"

@interface StoreView_iPad : UIViewController<UINavigationBarDelegate, UITableViewDelegate, UITableViewDataSource>
{
    NSArray *itemsArray;
    NSArray *itemsDescriptonArray;
    IBOutlet UITableView *itemsTable;
    IBOutlet CellStore *cellStore;
    IBOutlet UIView *footerView;
    IBOutlet UIButton *restoreButton;
    NSString *header;
    
    NSArray *_products;
    MBProgressHUD *_hud;
    
    //UIProgressView *restoreProgressView;
    //float restoreCounter;
    
}

- (IBAction) restorePurchases:(id)sender;
- (IBAction) buyButtonTapped:(id)sender;

@property (nonatomic, strong) NSString *header;
@property (retain) MBProgressHUD *hud;

@end
