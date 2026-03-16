import 'package:edu_management/register.dart';
import 'package:smooth_page_indicator/smooth_page_indicator.dart';

class BoardingScreen extends StatelessWidget {
  const BoardingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return CoreView<BoardingController>(
      builder: (context, model, child) {
        return Scaffold(
          body: _BuildBody(model: model),
        );
      },
      model: BoardingController(),
      onModelReady: (context) => {},
    );
  }
}

class _BuildBody extends StatelessWidget {
  const _BuildBody({required this.model});
  final BoardingController model;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Column(
          children: [
            Expanded(
              child: PageView.builder(
                onPageChanged: model.onPageChange,
                itemCount: model.boardingList.length,
                controller: model.pageController,
                itemBuilder: (context, index) {
                  return Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Image.asset(model.boardingList[index].image),
                      const SizedBox(height: 32), 
                      CustomText(text: model.boardingList[index].title, fontSize: heading, fontWeight: FontWeight.bold),
                      const SizedBox(height: 16), 
                      CustomText(text: model.boardingList[index].description, fontSize: regular, textAlign: TextAlign.center),
                    ],
                  );
                },
              ),
            ),
            SmoothPageIndicator(
              controller: model.pageController,
              count: model.boardingList.length,
              effect: WormEffect(
                dotHeight: 5, 
                dotWidth: 20,
                activeDotColor: AppColor.primaryColor,
                dotColor: AppColor.primaryColor.withAlpha(100),
              ),
            ), 
            const SizedBox(height: 24), 
            Row(
              spacing: 16, 
              children: [
                if (model.index != model.boardingList.length - 1) 
                  Expanded(child: BaseButtonV2(onPressed: () {}, text: 'Skip', backgroundColor: AppColor.whiteColor, textColor: AppColor.primaryColor, borderColor: AppColor.primaryColor)),
                Expanded(child: BaseButtonV2(onPressed: () {
                  context.push(Routes.loginView); 
                }, text: 'Next'))
              ]
            )
          ],
        ),
      ),
    );
  }
}